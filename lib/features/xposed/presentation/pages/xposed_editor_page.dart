import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:uuid/uuid.dart';
import 'package:JsxposedX/common/pages/toast.dart';
import 'package:JsxposedX/common/widgets/app_code_editor/widgets/code_find_panel_view.dart';
import 'package:JsxposedX/common/widgets/app_code_editor/app_code_editor.dart';
import 'package:JsxposedX/common/widgets/run_app_button.dart';
import 'package:JsxposedX/core/extensions/context_extensions.dart';
import 'package:JsxposedX/core/utils/js_formatter.dart';
import 'package:JsxposedX/core/utils/path_utils.dart';
import 'package:JsxposedX/features/xposed/presentation/constants/jsxposed_prompts.dart';
import 'package:JsxposedX/core/routes/routes/home_route.dart';
import 'package:JsxposedX/features/xposed/presentation/providers/xposed_action_provider.dart';
import 'package:JsxposedX/features/xposed/presentation/providers/xposed_query_provider.dart';
import 'package:JsxposedX/features/xposed/presentation/providers/logcat_provider.dart';
import 'package:JsxposedX/core/providers/pinia_provider.dart';
import 'package:JsxposedX/features/ai/presentation/providers/system/ai_system_providers.dart';
import 'package:JsxposedX/features/xposed/presentation/widgets/editor_tab_button.dart';
import 'package:JsxposedX/features/xposed/presentation/widgets/logcat_panel_view.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:re_editor/re_editor.dart';

class XposedEditorPage extends HookConsumerWidget {
  final String path;
  final String packageName;

  const XposedEditorPage({
    super.key,
    required this.path,
    required this.packageName,
  });

  Future<void> _prepareScriptRun(WidgetRef ref, String scriptName) async {
    final conversationId = 'standalone:$packageName:xposed:$scriptName';
    final key = 'jx_script_run_context_${packageName}_xposed_$scriptName';
    final pinia = ref.read(piniaProvider);
    final runId = const Uuid().v4();
    final startedAt = DateTime.now().toUtc();
    await ref
        .read(scriptLogRepositoryProvider)
        .startRun(
          runId: runId,
          conversationId: conversationId,
          source: 'xposed',
          scriptName: scriptName,
          startedAt: startedAt,
        );
    await pinia.setString(
      key: key,
      value: jsonEncode({
        'runId': runId,
        'conversationId': conversationId,
        'source': 'xposed',
        'scriptName': scriptName,
        'startedAt': startedAt.toIso8601String(),
      }),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useAutomaticKeepAlive();
    final controller = useMemoized(
      () => CodeLineEditingController.fromText(''),
    );
    useEffect(() => controller.dispose, []);

    final findController = useMemoized(() => CodeFindController(controller));
    useEffect(() => findController.dispose, []);

    final showLogcat = useState(false);
    final isLogcatFullscreen = useState(false);
    final promptsBuilder = useMemoized(() => buildJsxposedPromptsBuilder());
    final scriptName = useMemoized(
      () => PathUtils.getName(path: path, isXposedScript: true),
    );
    final scriptFileName = useMemoized(() => path.split('/').last);

    // Rebuild when findController.value changes (to show/hide panel)
    useListenable(findController);

    // 监听读取脚本内容的 Provider
    ref.listen(
      readJsScriptProvider(packageName: packageName, localPath: path),
      (previous, next) {
        next.whenData((content) {
          if (controller.text.isEmpty && content.isNotEmpty) {
            controller.text = content;
          }
        });
      },
    );

    final tabButtons = [
      _TabButtonData(
        name: context.l10n.formatCode,
        icon: Icons.format_align_left_rounded,
        color: Colors.orange,
        onClick: (CodeLineEditingController ctrl) {
          final text = ctrl.text;
          final formatted = JsFormatter.format(text);
          debugPrint('Formatted length: ${formatted.length}');
          if (formatted != text) {
            ctrl.text = formatted;
          }
        },
      ),
      _TabButtonData(
        name: context.l10n.search,
        icon: Icons.search_rounded,
        color: Colors.purple,
        onClick: (CodeLineEditingController ctrl) {
          findController.findInputController.clear();
          findController.replaceInputController.clear();
          if (findController.value == null) {
            findController.value = const CodeFindValue(
              option: CodeFindOption(
                caseSensitive: false,
                regex: false,
                pattern: '',
              ),
              replaceMode: false,
            );
          } else {
            findController.value = null;
          }
        },
      ),
      _TabButtonData(
        name: context.l10n.terminal,
        icon: Icons.terminal_rounded,
        color: showLogcat.value ? Colors.green : Colors.grey,
        onClick: (CodeLineEditingController ctrl) async {
          showLogcat.value = !showLogcat.value;
          if (showLogcat.value) {
            final console = ref.read(logcatProvider.notifier);
            await _prepareScriptRun(ref, scriptFileName);
            console.configureSession(
              'xposed',
              scriptFileName,
              conversationId: 'standalone:$packageName:xposed:$scriptFileName',
            );
            console.start(packageName);
          } else {
            ref.read(logcatProvider.notifier).stop();
            isLogcatFullscreen.value = false;
          }
        },
      ),
      _TabButtonData(
        name: context.l10n.apiManual,
        icon: Icons.menu_book_rounded,
        color: Colors.cyan,
        onClick: (CodeLineEditingController ctrl) {
          context.push(HomeRoute.apiManual);
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(scriptName),
            Text(
              scriptFileName,
              style: TextStyle(fontSize: 10.sp, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.save_outlined),
            tooltip: context.l10n.saveScript,
            onPressed: () async {
              await ref.read(
                createJsScriptProvider(
                  packageName: packageName,
                  content: controller.text,
                  localPath: path,
                ).future,
              );
              if (!context.mounted) return;
              ToastMessage.show(context.l10n.scriptSaved);
            },
          ),
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            tooltip: context.l10n.exportScript,
            onPressed: () async {
              final l10n = context.l10n;
              final dir = await getTemporaryDirectory();
              final tempFile = File('${dir.path}/$scriptFileName');
              await tempFile.writeAsBytes(utf8.encode(controller.text));
              await FilePicker.platform.saveFile(
                dialogTitle: l10n.exportScript,
                fileName: scriptFileName,
                bytes: utf8.encode(controller.text),
              );
              ToastMessage.show(l10n.scriptExported);
            },
          ),
          RunAppButton(
            packageName: packageName,
            onClick: () async {
              await ref.read(
                createJsScriptProvider(
                  packageName: packageName,
                  content: controller.text,
                  localPath: path,
                ).future,
              );
              final console = ref.read(logcatProvider.notifier);
              await _prepareScriptRun(ref, scriptFileName);
              console.configureSession(
                'xposed',
                scriptFileName,
                conversationId:
                    'standalone:$packageName:xposed:$scriptFileName',
              );
              await console.start(packageName);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          CodeEditorTapRegion(
            child: Container(
              height: 50.h,
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: tabButtons.map((btn) {
                    return Padding(
                      padding: EdgeInsets.only(right: 8.w),
                      child: EditorTabButton(
                        icon: btn.icon,
                        label: btn.name,
                        onTap: () => btn.onClick(controller),
                        color: btn.color,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          Divider(
            height: 1.h,
            thickness: 0.5,
            color: context.theme.dividerColor.withValues(alpha: 0.1),
          ),
          Expanded(
            child: Column(
              children: [
                if (!isLogcatFullscreen.value)
                  Expanded(
                    flex: showLogcat.value ? 2 : 1, // 如果显示 Logcat，则比例2:1
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      child: AppCodeEditor(
                        controller: controller,
                        findController: findController,
                        promptsBuilder: promptsBuilder,
                        findBuilder: (context, controller, readOnly) =>
                            CodeFindPanelView(
                              controller: controller,
                              readOnly: readOnly,
                            ),
                      ),
                    ),
                  ),
                if (showLogcat.value)
                  Expanded(
                    flex: 1,
                    child: LogcatPanelView(
                      isFullscreen: isLogcatFullscreen.value,
                      onToggleFullscreen: () =>
                          isLogcatFullscreen.value = !isLogcatFullscreen.value,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButtonData {
  final String name;
  final IconData icon;
  final FutureOr<void> Function(CodeLineEditingController) onClick;
  final Color? color;

  const _TabButtonData({
    required this.name,
    required this.icon,
    required this.onClick,
    this.color,
  });
}
