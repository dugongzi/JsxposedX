package com.jsxposed.x

import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.util.Log
import com.jsxposed.x.bridge.DesktopBridgeMessengerHolder
import com.jsxposed.x.bridge.DesktopConnectionReporter
import com.jsxposed.x.core.bridge.lsposed_native.LSPosed
import com.jsxposed.x.core.utils.log.LogX
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private val mainHandler = Handler(Looper.getMainLooper())
    private var pendingLsposedCheck: Runnable? = null
    private var desktopBridgeStartRequested = false

    companion object {
        private const val TAG = "FINDBUGS"
        private const val STARTUP_TAG = "JSX_STARTUP"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        val startedAt = SystemClock.elapsedRealtime()
        super.configureFlutterEngine(flutterEngine)
        Log.i(STARTUP_TAG, "configureFlutterEngine: super=${SystemClock.elapsedRealtime() - startedAt}ms")

        var stageStartedAt = SystemClock.elapsedRealtime()
        NativeProvider.registerAll(this, flutterEngine.dartExecutor.binaryMessenger)
        Log.i(STARTUP_TAG, "NativeProvider.registerAll=${SystemClock.elapsedRealtime() - stageStartedAt}ms")

        stageStartedAt = SystemClock.elapsedRealtime()
        DesktopConnectionReporter.attach(flutterEngine.dartExecutor.binaryMessenger)
        DesktopBridgeMessengerHolder.attach(flutterEngine.dartExecutor.binaryMessenger)
        Log.i(STARTUP_TAG, "Desktop bridge messenger attach=${SystemClock.elapsedRealtime() - stageStartedAt}ms")
        Log.d(TAG, "NativeProvider registered")
    }

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        val startedAt = SystemClock.elapsedRealtime()
        super.onCreate(savedInstanceState)
        Log.i(STARTUP_TAG, "MainActivity.onCreate super total=${SystemClock.elapsedRealtime() - startedAt}ms")
        Log.d(TAG, "MainActivity.onCreate")
    }

    override fun onFlutterUiDisplayed() {
        super.onFlutterUiDisplayed()
        // Cold engine startup can block the main loop beyond the foreground-service deadline.
        // Request the service once the first frame is visible and the loop can create it.
        if (!desktopBridgeStartRequested) {
            desktopBridgeStartRequested = true
            mainHandler.post {
                if (!isFinishing && !isDestroyed) startDesktopBridgeService()
            }
        }
    }

    private fun startDesktopBridgeService() {
        val startedAt = SystemClock.elapsedRealtime()
        val serviceIntent = Intent(this, DesktopBridgeForegroundService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(serviceIntent)
        } else {
            startService(serviceIntent)
        }
        Log.i(STARTUP_TAG, "startDesktopBridgeService call=${SystemClock.elapsedRealtime() - startedAt}ms")
        Log.d(TAG, "Desktop bridge service started")
    }

    override fun onResume() {
        super.onResume()
        Log.d(TAG, "MainActivity.onResume")
        LSPosed.initService(applicationContext)
        scheduleOneTimeLsposedCheck()
    }

    override fun onPause() {
        super.onPause()
        Log.d(TAG, "MainActivity.onPause")
        pendingLsposedCheck?.let { mainHandler.removeCallbacks(it) }
    }

    override fun onDestroy() {
        pendingLsposedCheck?.let { mainHandler.removeCallbacks(it) }
        NativeProvider.dispose(flutterEngine?.dartExecutor?.binaryMessenger)
        super.onDestroy()
    }

    private fun scheduleOneTimeLsposedCheck() {
        pendingLsposedCheck?.let { mainHandler.removeCallbacks(it) }
        val task = Runnable {
            if (LSPosed.isServiceConnected()) {
                LogX.d("FixHookError", "LSPosed connected, skip auto restart")
                return@Runnable
            }

            LogX.w(
                "FixHookError",
                "LSPosed not connected after cold start, skip auto relaunch to avoid interrupting Frida/HookJsXposed"
            )
        }
        pendingLsposedCheck = task
        mainHandler.postDelayed(task, 3500L)
    }
}
