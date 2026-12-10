import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:JsxposedX/features/ai/domain/contracts/ai_chat_environment_adapter.dart';
import 'package:JsxposedX/features/ai/domain/models/ai_chat_environment_snapshot.dart';
import 'package:JsxposedX/features/ai/domain/models/ai_context.dart';
import 'package:JsxposedX/features/ai/domain/environments/apk_reverse_prompt_builder.dart';
import 'package:JsxposedX/features/ai/domain/environments/ai_tool_runtime_context.dart';
import 'package:JsxposedX/features/ai/domain/environments/skill_tool_handlers.dart';
import 'package:JsxposedX/features/ai/domain/services/ai_conversation_export_service.dart';
import 'package:JsxposedX/features/ai/domain/services/ai_tool_registry.dart';
import 'package:JsxposedX/features/ai/domain/services/tool_executor.dart';
import 'package:JsxposedX/features/apk_analysis/domain/repositories/apk_analysis_action_repository.dart';
import 'package:JsxposedX/features/apk_analysis/domain/repositories/apk_analysis_query_repository.dart';
import 'package:JsxposedX/features/so_analysis/data/datasources/so_analysis_datasource.dart';

import 'package:JsxposedX/features/ai/domain/environments/apk_reverse_chat_tools_spec.dart';

class ApkReverseChatEnvironmentAdapter implements AiChatEnvironmentAdapter {
  ApkReverseChatEnvironmentAdapter({
    required this.packageName,
    required this.isZh,
    required this.conversationBinding,
    required ApkAnalysisActionRepository apkActionRepository,
    required ApkAnalysisQueryRepository apkQueryRepository,
    required SoAnalysisDatasource soDataSource,
    required AiConversationExportService exportService,
  }) : _apkActionRepository = apkActionRepository,
       _apkQueryRepository = apkQueryRepository,
       _soDataSource = soDataSource,
       _exportService = exportService;

  final String packageName;
  final bool isZh;
  final ScriptConversationBinding conversationBinding;
  final ApkAnalysisActionRepository _apkActionRepository;
  final ApkAnalysisQueryRepository _apkQueryRepository;
  final SoAnalysisDatasource _soDataSource;
  final AiConversationExportService _exportService;

  /// 初始化进度文案，供界面实时展示当前所处步骤
  final ValueNotifier<String> progress = ValueNotifier('');

  void _step(String zh, String en) => progress.value = isZh ? zh : en;

  String? _sessionId;
  List<String> _dexPaths = const [];
  bool _isDisposed = false;

  @override
  String get scopeId => packageName;

  @override
  String get environmentVersion =>
      'apk_reverse:${isZh ? "zh" : "en"}:so_tools_v2_manual_lookup';

  String? get sessionId => _sessionId;

  List<String> get dexPaths => _dexPaths;

  @override
  Future<AiChatEnvironmentSnapshot> initialize() async {
    // 适配器现在是 keepAlive 复用的，但仍允许「销毁后再初始化」（例如重试、
    // 或旧逻辑在卸载时调用过一次 dispose），因此这里复位而不是直接抛异常。
    _isDisposed = false;

    final previousSessionId = _sessionId;
    if (previousSessionId != null && previousSessionId.isNotEmpty) {
      // 旧会话关闭不阻塞新会话打开
      unawaited(
        _apkActionRepository
            .closeApkSession(previousSessionId)
            .catchError((_) {}),
      );
    }

    _step('(1/6) 打开 APK 会话…', '(1/6) Opening APK session…');
    final nextSessionId = await _apkActionRepository.openApkSession(
      packageName,
    );
    if (_isDisposed) {
      // 初始化期间已被销毁：关闭刚打开的会话，避免泄漏
      unawaited(
        _apkActionRepository.closeApkSession(nextSessionId).catchError((_) {}),
      );
      throw StateError('APK reverse environment has been disposed');
    }
    _sessionId = nextSessionId;

    _step('(2/6) 解析 Manifest…', '(2/6) Parsing manifest…');
    final manifest = await _apkQueryRepository.parseManifest(nextSessionId);
    _step('(3/6) 读取 APK 文件列表…', '(3/6) Listing APK files…');
    final assets = await _apkQueryRepository.getApkAssets(nextSessionId);
    final soFiles = assets
        .where((asset) => asset.name.endsWith('.so'))
        .map((asset) => asset.path)
        .toList(growable: false);
    _dexPaths = assets
        .where((asset) => asset.name.endsWith('.dex'))
        .map((asset) => asset.path)
        .toList(growable: false);

    final apkContext = AiApkContext.fromManifest(manifest, soFiles: soFiles);
    _step('(4/6) 准备 API 手册…', '(4/6) Preparing API manuals…');
    final manualBundle = await ApkReversePromptBuilder.exportManualBundle(
      isZh: isZh,
    );
    final basePrompt = ApkReversePromptBuilder(isZh: isZh)
        .withApkContext(apkContext)
        .withManualBundle(manualBundle)
        .withTools()
        .buildSystemPrompt();
    _step('(5/6) 加载技能…', '(5/6) Loading skills…');
    final skillPrompt = await SkillPromptBuilder.build(isZh: isZh);
    _step('(6/6) 装配工具…', '(6/6) Assembling tools…');
    final systemPrompt = skillPrompt.isEmpty
        ? basePrompt
        : '$basePrompt\n\n$skillPrompt';

    final allRegs = [
      ...AiToolRegistry.skills(),
      ...AiToolRegistry.apkReverse(includeSoTools: true),
      ...AiToolRegistry.scriptLifecycle(),
      ...AiToolRegistry.contentProduction(),
      ...AiToolRegistry.dataAnalysis(),
      ...AiToolRegistry.systemControl(),
      ...AiToolRegistry.multimodal(),
    ];

    final ctx = ApkReverseToolRuntimeContext(
      repo: _apkQueryRepository,
      soDataSource: _soDataSource,
      sessionId: nextSessionId,
      dexPaths: _dexPaths,
      conversationBinding: conversationBinding,
      packageName: packageName,
      isZh: isZh,
      exportService: _exportService,
    );
    final toolsSpec = ApkReverseChatToolsSpec(
      includeSoTools: true,
      definitionsOverride: allRegs
          .map((r) => r.definition)
          .toList(growable: false),
    );
    return AiChatEnvironmentSnapshot.ready(
      scopeId: scopeId,
      environmentVersion: environmentVersion,
      systemPrompt: systemPrompt,
      toolsSpec: toolsSpec,
      toolDefinitions: toolsSpec.toolDefinitions,
      toolExecutor: ToolExecutor(
        handlers: {
          for (final r in allRegs) r.definition.name: r.handlerFactory(ctx),
        },
        registrations: {for (final r in allRegs) r.definition.name: r},
      ),
    );
  }

  @override
  Future<void> dispose() async {
    if (_isDisposed) {
      return;
    }
    _isDisposed = true;
    final activeSessionId = _sessionId;
    _sessionId = null;
    _dexPaths = const [];
    if (activeSessionId == null || activeSessionId.isEmpty) {
      return;
    }
    await _apkActionRepository.closeApkSession(activeSessionId);
  }
}
