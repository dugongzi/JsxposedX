package com.jsxposed.x

import android.app.Application
import android.os.SystemClock
import android.util.Log
import com.jsxposed.x.core.bridge.lsposed_native.LSPosed
import com.jsxposed.x.core.utils.log.LogX

class App : Application() {
    override fun onCreate() {
        val startedAt = SystemClock.elapsedRealtime()
        super.onCreate()
        Log.i(STARTUP_TAG, "Application.onCreate entered")
        LogX.d("FixHookError", "App.onCreate")
        val lsposedStartedAt = SystemClock.elapsedRealtime()
        LSPosed.initService(this)
        Log.i(STARTUP_TAG, "LSPosed.initService duration=${SystemClock.elapsedRealtime() - lsposedStartedAt}ms")
        LogX.d("FixHookError", "App.onCreate initService done")
        Log.i(STARTUP_TAG, "Application.onCreate total=${SystemClock.elapsedRealtime() - startedAt}ms")
    }

    private companion object {
        const val STARTUP_TAG = "JSX_STARTUP"
    }
}
