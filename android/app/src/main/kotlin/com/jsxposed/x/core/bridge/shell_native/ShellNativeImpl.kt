package com.jsxposed.x.core.bridge.shell_native

import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import java.io.ByteArrayOutputStream
import java.io.InputStream
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

/**
 * shell_exec 的原生实现。
 *
 * 1. 不占主线程：Pigeon 的 handler 在 Android 主线程上被调用，`@async` 只是回调
 *    风格，不会自动切线程。命令放到独立线程池执行，结果再投递回主线程回调。
 * 2. 以「进程退出」为完成条件，而不是「输出管道 EOF」：命令拉起后台子进程
 *    （`&`、`am start`、守护进程等）时，子进程继承了管道写端，主进程退出后
 *    EOF 也不会到来。进程退出后只给读线程一个很短的收尾窗口，读到多少返回多少。
 * 3. 超时真正终止：超时后 destroyForcibly 进程并关闭管道，读线程随之结束，
 *    不留下泄漏的线程和进程。
 */
class ShellNativeImpl(context: Context) : ShellNative {

    companion object {
        /** 进程退出后等待管道剩余数据读完的收尾窗口。 */
        private const val DRAIN_AFTER_EXIT_MS = 300L

        /**
         * 单路输出保留上限，仅作内存兜底：超出部分继续读取（避免子进程写满管道
         * 阻塞）但丢弃。文件查看页会用 `base64` 走这条通道读整张图片，上限不能
         * 设得太小，否则图片会被截断损坏。
         */
        private const val MAX_OUTPUT_BYTES = 32 * 1024 * 1024
    }

    private val executor = Executors.newCachedThreadPool { runnable ->
        Thread(runnable, "shell-exec").apply { isDaemon = true }
    }
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun executeShell(
        command: String,
        useSu: Boolean,
        timeoutSeconds: Long,
        callback: (Result<ShellResult>) -> Unit
    ) {
        executor.execute {
            val result = try {
                runCommand(command, useSu, timeoutSeconds)
            } catch (e: Throwable) {
                // 必须兜住所有异常：线程池里抛出的异常不会传回 Dart，回调不触发会让
                // Dart 侧的 Future 永远挂起。
                ShellResult(exitCode = -1, stdout = "", stderr = "EXCEPTION: ${e.message}")
            }
            mainHandler.post { callback(Result.success(result)) }
        }
    }

    private fun runCommand(command: String, useSu: Boolean, timeoutSeconds: Long): ShellResult {
        val argv = if (useSu) listOf("su", "-c", command) else listOf("sh", "-c", command)
        val process = ProcessBuilder(argv).start()
        // 关闭 stdin：部分 su 实现及交互式命令在 stdin 未关闭时会一直等待输入。
        runCatching { process.outputStream.close() }

        // stdout / stderr 各自独立线程并发读取，任一管道写满都不会卡住子进程。
        val stdout = StreamCollector(process.inputStream, "shell-exec-out").apply { start() }
        val stderr = StreamCollector(process.errorStream, "shell-exec-err").apply { start() }

        val exited = waitForExit(process, TimeUnit.SECONDS.toMillis(timeoutSeconds.coerceAtLeast(1)))
        if (!exited) {
            // destroyForcibly(SIGKILL) 需要 API 26，低版本退回 destroy(SIGTERM)。
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                process.destroyForcibly()
            } else {
                process.destroy()
            }
            waitForExit(process, 1000L)
        }

        val outDrained = stdout.finish(DRAIN_AFTER_EXIT_MS)
        val errDrained = stderr.finish(DRAIN_AFTER_EXIT_MS)

        val notes = buildList {
            if (!exited) {
                add("TIMEOUT: command exceeded ${timeoutSeconds}s limit, process killed")
            } else if (!outDrained || !errDrained) {
                add(
                    "NOTE: process exited but a background child still holds the output " +
                        "pipe; output written after exit was not collected"
                )
            }
            if (stdout.truncated) add("NOTE: stdout truncated to ${MAX_OUTPUT_BYTES / 1024 / 1024}MB")
            if (stderr.truncated) add("NOTE: stderr truncated to ${MAX_OUTPUT_BYTES / 1024 / 1024}MB")
        }

        val stderrText = (listOf(stderr.text().trim()) + notes)
            .filter { it.isNotEmpty() }
            .joinToString("\n")

        return ShellResult(
            exitCode = if (exited) process.exitValue().toLong() else -1L,
            stdout = stdout.text().trim(),
            stderr = stderrText,
        )
    }

    /**
     * 等待进程退出，最多 [timeoutMs] 毫秒。`Process.waitFor(timeout, unit)` 需要
     * API 26，这里用 exitValue 轮询实现，兼容全部 minSdk。
     */
    private fun waitForExit(process: Process, timeoutMs: Long): Boolean {
        val deadline = SystemClock.uptimeMillis() + timeoutMs
        while (true) {
            try {
                process.exitValue()
                return true
            } catch (running: IllegalThreadStateException) {
                // exitValue 在进程仍在运行时抛出，继续等待。
            }
            val remaining = deadline - SystemClock.uptimeMillis()
            if (remaining <= 0) return false
            Thread.sleep(minOf(remaining, 20L))
        }
    }

    /** 在独立线程中持续读取一路输出，可在任意时刻取走已读到的内容。 */
    private class StreamCollector(
        private val stream: InputStream,
        name: String,
    ) {
        private val buffer = ByteArrayOutputStream()
        private val lock = Any()

        @Volatile
        var truncated = false
            private set

        private val thread = Thread({
            runCatching {
                val chunk = ByteArray(8 * 1024)
                while (true) {
                    val read = stream.read(chunk)
                    if (read < 0) break
                    synchronized(lock) {
                        val room = MAX_OUTPUT_BYTES - buffer.size()
                        if (room > 0) buffer.write(chunk, 0, minOf(read, room))
                        if (read > room) truncated = true
                    }
                }
            }
        }, name).apply { isDaemon = true }

        fun start() = thread.start()

        /**
         * 等待读线程在 [timeoutMs] 内读完；仍未结束说明管道被后台子进程持有，
         * 直接关闭管道让读线程退出。返回是否在窗口内正常读到 EOF。
         */
        fun finish(timeoutMs: Long): Boolean {
            thread.join(timeoutMs)
            val drained = !thread.isAlive
            runCatching { stream.close() }
            if (!drained) thread.join(timeoutMs)
            return drained
        }

        fun text(): String = synchronized(lock) { buffer.toString(Charsets.UTF_8.name()) }
    }
}
