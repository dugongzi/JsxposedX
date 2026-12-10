package com.jsxposed.x

import com.jsxposed.x.core.bridge.apk_analysis_native.ApkAnalysisNative
import com.jsxposed.x.core.bridge.apk_analysis_native.ApkAnalysisNativeImpl
import com.jsxposed.x.core.bridge.app_native.AppNative
import com.jsxposed.x.core.bridge.pinia_native.PiniaNativeImpl
import com.jsxposed.x.core.bridge.file_picker_native.OverlayFilePickerNative
import com.jsxposed.x.core.bridge.zygisk_frida_native.ZygiskFridaNative
import com.jsxposed.x.core.bridge.zygisk_frida_native.ZygiskFridaNativeImpl
import com.jsxposed.x.core.bridge.status_management_native.StatusManagementNative
import com.jsxposed.x.core.bridge.status_management_native.StatusManagementNativeImpl
import com.jsxposed.x.core.bridge.app_native.AppNativeImpl
import com.jsxposed.x.core.bridge.memory_tool_native.MemoryToolNative
import com.jsxposed.x.core.bridge.memory_tool_native.MemoryToolNativeImpl
import com.jsxposed.x.core.bridge.pinia_native.PiniaNative
import com.jsxposed.x.core.bridge.project_native.ProjectNative
import com.jsxposed.x.core.bridge.project_native.ProjectNativeImpl
import com.jsxposed.x.core.bridge.url_helper_native.UrlHelperNative
import com.jsxposed.x.core.bridge.so_analysis_native.SoAnalysisNative
import com.jsxposed.x.core.bridge.so_analysis_native.SoAnalysisNativeImpl
import com.jsxposed.x.core.bridge.lsposed_native.LSPosedNative
import com.jsxposed.x.core.bridge.lsposed_native.LSPosedNativeImpl
import com.jsxposed.x.core.bridge.shell_native.ShellNative
import com.jsxposed.x.core.bridge.shell_native.ShellNativeImpl
import io.flutter.plugin.common.BinaryMessenger

object NativeProvider {
    private const val TAG = "NativeProvider"

    private var appNativeImpl: AppNativeImpl? = null
    private var projectNativeImpl: ProjectNativeImpl? = null
    private var apkAnalysisImpl: ApkAnalysisNativeImpl? = null
    private var soAnalysisImpl: SoAnalysisNativeImpl? = null
    private var memoryToolImpl: MemoryToolNativeImpl? = null

    /** 当前生效的 messenger；只有注册者本人销毁时才清理，避免旧 Activity 的 onDestroy 取消新实例的协程作用域 */
    private var activeMessenger: BinaryMessenger? = null

    @Synchronized
    fun registerAll(context: android.content.Context, messenger: BinaryMessenger) {
        android.util.Log.d(
            TAG,
            "registerAll messenger=${System.identityHashCode(messenger)} " +
                "prevActive=${activeMessenger?.let { System.identityHashCode(it) }} " +
                "prevApkImpl=${apkAnalysisImpl?.let { System.identityHashCode(it) }}",
        )
        activeMessenger = messenger
        PiniaNative.setUp(messenger, PiniaNativeImpl(context))
        StatusManagementNative.setUp(messenger, StatusManagementNativeImpl(context))
        appNativeImpl?.dispose()
        appNativeImpl = AppNativeImpl(context)
        AppNative.setUp(messenger, appNativeImpl)
        projectNativeImpl?.cleanup()
        projectNativeImpl = ProjectNativeImpl(context)
        ProjectNative.setUp(messenger, projectNativeImpl)
        soAnalysisImpl?.cleanup()
        apkAnalysisImpl?.cleanup()
        memoryToolImpl?.cleanup()
        val nextApkAnalysisImpl = ApkAnalysisNativeImpl(context)
        val nextSoAnalysisImpl = SoAnalysisNativeImpl(
            context,
            nextApkAnalysisImpl.sharedSession,
        )
        val nextMemoryToolImpl = MemoryToolNativeImpl(context)
        apkAnalysisImpl = nextApkAnalysisImpl
        soAnalysisImpl = nextSoAnalysisImpl
        memoryToolImpl = nextMemoryToolImpl
        ApkAnalysisNative.setUp(messenger, nextApkAnalysisImpl)
        SoAnalysisNative.setUp(messenger, nextSoAnalysisImpl)
        MemoryToolNative.setUp(messenger, nextMemoryToolImpl)
        LSPosedNative.setUp(messenger, LSPosedNativeImpl(context))
        ZygiskFridaNative.setUp(messenger, ZygiskFridaNativeImpl(context))
        OverlayFilePickerNative.register(context, messenger)
        UrlHelperNative.register(context, messenger)
        ShellNative.setUp(messenger, ShellNativeImpl(context))
    }

    @Synchronized
    fun dispose(messenger: BinaryMessenger?) {
        android.util.Log.d(
            TAG,
            "dispose messenger=${messenger?.let { System.identityHashCode(it) }} " +
                "active=${activeMessenger?.let { System.identityHashCode(it) }}",
        )
        // 已被新的引擎/Activity 重新注册，旧实例销毁不得清理新实例
        if (messenger == null || messenger !== activeMessenger) return
        activeMessenger = null
        appNativeImpl?.dispose()
        appNativeImpl = null
        projectNativeImpl?.cleanup()
        projectNativeImpl = null
        soAnalysisImpl?.cleanup()
        soAnalysisImpl = null
        apkAnalysisImpl?.cleanup()
        apkAnalysisImpl = null
        memoryToolImpl?.cleanup()
        memoryToolImpl = null
    }
}
