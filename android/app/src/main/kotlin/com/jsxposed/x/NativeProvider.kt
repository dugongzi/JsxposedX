package com.jsxposed.x

import android.util.Log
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
import java.util.IdentityHashMap

/**
 * 原生桥接注册中心。
 *
 * 有状态的实现（持有协程作用域、会话、守护进程连接）按 messenger 各自持有，
 * 每个 Flutter 引擎一套，互不干扰。
 *
 * 原先是全局单例：任何一次 registerAll 都会先 cleanup 上一套实例。进程被前台
 * 服务保活时，MainActivity 可能被再次创建（例如从通知重新进入），新引擎注册会
 * 取消旧引擎仍在使用的协程作用域；旧引擎之后的 Pigeon 调用落到已取消的
 * scope 上，launch 被静默丢弃、回调永不返回，Dart 侧工具全部卡在「加载中」
 * 直到超时，打开 APK 会话则直接报「scope 已取消」。
 */
object NativeProvider {
    private const val TAG = "NativeProvider"

    /** 单个引擎持有的有状态实现，随该引擎所属 Activity 销毁一起清理。 */
    private class Registration(
        val app: AppNativeImpl,
        val project: ProjectNativeImpl,
        val apkAnalysis: ApkAnalysisNativeImpl,
        val soAnalysis: SoAnalysisNativeImpl,
        val memoryTool: MemoryToolNativeImpl,
    ) {
        fun dispose() {
            app.dispose()
            project.cleanup()
            soAnalysis.cleanup()
            apkAnalysis.cleanup()
            memoryTool.cleanup()
        }
    }

    /** 按 messenger 身份（而非 equals）区分引擎。 */
    private val registrations = IdentityHashMap<BinaryMessenger, Registration>()

    @Synchronized
    fun registerAll(context: android.content.Context, messenger: BinaryMessenger) {
        // 同一引擎重复 configure 时只替换它自己的旧实例，不触碰其它引擎。
        registrations.remove(messenger)?.dispose()

        val app = AppNativeImpl(context)
        val project = ProjectNativeImpl(context)
        val apkAnalysis = ApkAnalysisNativeImpl(context)
        val soAnalysis = SoAnalysisNativeImpl(context, apkAnalysis.sharedSession)
        val memoryTool = MemoryToolNativeImpl(context)
        registrations[messenger] = Registration(app, project, apkAnalysis, soAnalysis, memoryTool)
        Log.d(
            TAG,
            "registerAll messenger=${System.identityHashCode(messenger)} " +
                "engines=${registrations.size}",
        )

        PiniaNative.setUp(messenger, PiniaNativeImpl(context))
        StatusManagementNative.setUp(messenger, StatusManagementNativeImpl(context))
        AppNative.setUp(messenger, app)
        ProjectNative.setUp(messenger, project)
        ApkAnalysisNative.setUp(messenger, apkAnalysis)
        SoAnalysisNative.setUp(messenger, soAnalysis)
        MemoryToolNative.setUp(messenger, memoryTool)
        LSPosedNative.setUp(messenger, LSPosedNativeImpl(context))
        ZygiskFridaNative.setUp(messenger, ZygiskFridaNativeImpl(context))
        OverlayFilePickerNative.register(context, messenger)
        UrlHelperNative.register(context, messenger)
        ShellNative.setUp(messenger, ShellNativeImpl(context))
    }

    /** 只清理 [messenger] 所属引擎的实例；其它仍存活的引擎不受影响。 */
    @Synchronized
    fun dispose(messenger: BinaryMessenger?) {
        if (messenger == null) return
        val registration = registrations.remove(messenger) ?: return
        Log.d(
            TAG,
            "dispose messenger=${System.identityHashCode(messenger)} " +
                "engines=${registrations.size}",
        )
        registration.dispose()
    }
}
