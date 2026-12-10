package com.jsxposed.x.core.bridge.apk_analysis_native

import android.content.Context
import com.jsxposed.x.core.utils.shell.Shell
import java.io.File
import java.util.UUID

class ApkSession(private val context: Context) {
    private val sessions = mutableMapOf<String, String>()

    /** 耗时的路径解析（可能走 su 复制）在锁外执行，避免一个慢调用堵死所有会话操作 */
    fun openSession(packageName: String): String {
        val sessionId = UUID.randomUUID().toString()
        val apkPath = context.packageManager.getApplicationInfo(packageName, 0).publicSourceDir
        val localPath = resolveLocalPath(apkPath, sessionId)
        synchronized(this) { sessions[sessionId] = localPath }
        return sessionId
    }

    @Synchronized
    fun getLocalPath(sessionId: String): String =
        sessions[sessionId] ?: throw IllegalStateException("Session not found: $sessionId")

    @Synchronized
    fun closeSession(sessionId: String) {
        val path = sessions.remove(sessionId) ?: return
        val file = File(path)
        if (file.canonicalPath.startsWith(context.cacheDir.canonicalPath)) {
            file.delete()
        }
    }

    @Synchronized
    fun closeAll() {
        sessions.keys.toList().forEach(::closeSession)
    }

    private fun resolveLocalPath(apkPath: String, sessionId: String): String {
        return try {
            File(apkPath).inputStream().close()
            apkPath
        } catch (e: Exception) {
            val tmp = File(context.cacheDir, "apk_session_$sessionId.apk")
            val result = Shell(su = true).copy(apkPath, tmp.absolutePath)
            if (!tmp.exists()) {
                throw IllegalStateException("无法读取 APK（root 复制失败）：$result")
            }
            Shell(su = true).execute("chmod 644 '${tmp.absolutePath}'")
            tmp.absolutePath
        }
    }
}
