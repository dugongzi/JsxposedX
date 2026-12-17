import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;

import 'package:JsxposedX/core/enums/ai_api_type.dart';
import 'package:JsxposedX/core/models/ai_config.dart';
import 'package:JsxposedX/core/providers/locale_provider.dart';
import 'package:JsxposedX/features/ai/application/chat/ai_chat_session_controller.dart';
import 'package:JsxposedX/features/ai/application/chat/ai_chat_session_environment.dart';
import 'package:JsxposedX/features/ai/application/chat/ai_chat_session_state.dart';
import 'package:JsxposedX/features/ai/domain/contracts/ai_chat_tool_executor_contract.dart';
import 'package:JsxposedX/features/ai/domain/models/ai_chat_environment_snapshot.dart';
import 'package:JsxposedX/features/ai/domain/models/ai_tool_definition.dart';
import 'package:JsxposedX/features/ai/domain/models/ai_chat_session_context.dart';
import 'package:JsxposedX/features/ai/domain/models/ai_question.dart';
import 'package:JsxposedX/features/ai/domain/models/ai_response_issue.dart';
import 'package:JsxposedX/features/ai/domain/models/ai_session_init_state.dart';
import 'package:JsxposedX/features/ai/domain/models/ai_tool_call.dart';
import 'package:JsxposedX/features/ai/domain/repositories/ai_conversation_repository.dart';
import 'package:JsxposedX/features/ai/domain/services/ai_multimodal_message_codec.dart';
import 'package:JsxposedX/features/ai/infrastructure/migration/legacy_ai_conversation_migrator.dart';
import 'package:JsxposedX/features/ai/infrastructure/services/ai_connection_test_service.dart';
import 'package:JsxposedX/features/ai/presentation/providers/chat/ai_chat_query_provider.dart';
import 'package:JsxposedX/features/ai/presentation/providers/config/ai_config_query_provider.dart';
import 'package:JsxposedX/features/ai/presentation/providers/config/disabled_tools_store.dart';
import 'package:JsxposedX/features/ai/presentation/providers/config/user_risky_tools_store.dart';
import 'package:JsxposedX/features/ai/presentation/providers/plan/ai_plan_provider.dart';
import 'package:JsxposedX/features/ai/presentation/providers/ask/ai_ask_provider.dart';
import 'package:JsxposedX/features/ai/presentation/providers/system/ai_catalog_actions_provider.dart';
import 'package:JsxposedX/features/ai/presentation/providers/system/ai_system_providers.dart';
import 'package:JsxposedX/features/ai/presentation/mappers/ai_chat_view_message_mapper.dart';
import 'package:JsxposedX/features/ai/presentation/states/ai_chat_runtime_state.dart';
import 'package:JsxposedX/features/ai/presentation/states/ai_chat_session_view.dart';
import 'package:JsxposedX/features/ai/presentation/states/ai_chat_view_message.dart';
import 'package:JsxposedX/features/ai/presentation/states/ai_tool_invocation_view.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import 'package:JsxposedX/features/ai/domain/models/ai_system_models.dart'
    as standard;
import 'package:JsxposedX/features/ai/domain/ports/ai_tool_executor.dart';

part 'ai_chat_action_provider.g.dart';

@Riverpod(keepAlive: true)
Future<bool> aiStatus(Ref ref) async {
  // 必须 await 配置加载完成：配置 provider 被 invalidate 后重建时处于
  // AsyncLoading（此时 .value 为 null），若直接用 .value 判断会误判为
  // “未激活”，而 keepAlive 会把这次误判缓存下来，直到下次手动刷新。
  final config = await ref.watch(aiConfigProvider.future);
  if (config.apiUrl.isEmpty) return false;
  try {
    await ref.read(aiConnectionTestServiceProvider).test(config);
    return true;
  } catch (_) {
    return false;
  }
}

@riverpod
AiConnectionTestService aiConnectionTestService(Ref ref) {
  return AiConnectionTestService(ref.watch(aiDioProvider));
}

// 聊天运行时常驻：离开逆向页后状态、执行体与后台流式任务都继续存活
// （与 Aisupass 的 keepAlive 同源）。否则页面卸载即销毁，重进时要重新
// 加载会话、重建工具环境，表现为「每次进入都要初始化一遍」。
@Riverpod(keepAlive: true)
class AiChatAction extends _$AiChatAction {
  static const _viewMapper = AiChatViewMessageMapper();
  final StreamController<String> _streamingContentController =
      StreamController<String>.broadcast();
  final StreamController<bool> _streamingThinkingController =
      StreamController<bool>.broadcast();
  final Set<String> _migratedPackages = <String>{};

  /// 每个会话的执行体。与 Aisupass 同源：单例 notifier 内用 Map 并发管理多个
  /// 会话，切走一个会话不会打断它的流式接收。键为会话 id。
  final Map<String, _SessionJob> _jobs = <String, _SessionJob>{};

  /// 活跃后台 job 上限：超出后淘汰最久未访问且 idle 的会话，避免多路连接
  /// 长期占用内存与电量。全部忙碌时允许临时超出，不阻塞用户。
  static const int _maxJobs = 3;

  AiChatSessionEnvironment? _environment;
  AiChatEnvironmentSnapshot? _lastSnapshot;
  bool _disposed = false;

  /// 当前正在查看的会话执行体；没有则返回 null。
  _SessionJob? get _currentJob => _jobs[state.currentSessionId];

  /// 当前会话的控制器。保留该 getter 以兼容既有调用点。
  AiChatSessionController? get _sessionController => _currentJob?.controller;

  /// 当前会话是否已完成初始化。
  bool get _sessionReady => _currentJob?.ready ?? false;

  /// 记录最近一次发送是否携带图片：带图片的请求失败后需要提示用户
  /// 为该模型配置图片能力，避免用户不知道“整个对话为什么废了”。
  bool _lastSendHadImage = false;

  /// 流式正文的当前累积值。仅作为气泡重新挂载时 useState 的种子，
  /// 不放进 state，避免每次增量都触发一次状态通知。
  String _lastStreamingContent = '';

  // ── 流式增量映射缓存 ────────────────────────────────────────────────
  // 流式期间 next.messages 的引用保持不变（freezed copyWith 未传 messages），
  // 因此只在会话/消息/阶段真正变化时才重新 mapHistory；否则复用缓存，
  // 且仅当流式消息的可视元信息变化时才重建展示列表。
  String? _mappedConversationId;
  List<standard.AiMessage>? _mappedSource;
  AiChatSessionPhase? _mappedPhase;
  String? _mappedStreamingId;
  List<AiChatViewMessage>? _displayCache;
  AiChatViewMessage? _cachedStreaming;

  Stream<String> get streamingContentStream =>
      _streamingContentController.stream;

  Stream<bool> get streamingThinkingStream =>
      _streamingThinkingController.stream;

  /// 流式正文的当前累积值，仅供重新挂载的气泡在 useState 初始化时作为
  /// 种子；不参与状态通知，也不触发重建。
  String get streamingTextSnapshot => _lastStreamingContent;

  @override
  AiChatRuntimeState build({required String packageName}) {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      for (final job in _jobs.values) {
        unawaited(job.subscription?.cancel());
        unawaited(job.controller.close());
      }
      _jobs.clear();
      unawaited(_streamingContentController.close());
      unawaited(_streamingThinkingController.close());
    });
    ref.listen(aiConfigProvider, (previous, next) {
      final before = previous?.value;
      final after = next.value;
      if (_disposed || after == null) return;
      if (before?.id == after.id &&
          before?.moduleName == after.moduleName &&
          before?.apiType == after.apiType &&
          before?.apiUrl == after.apiUrl) {
        return;
      }
      if (_lastSnapshot != null) {
        _environment = _standardEnvironment(_lastSnapshot!);
        state = state.copyWith(toolDefinitions: _environment!.toolDefinitions);
      }
      unawaited(_attachSession());
    });

    // 监听工具开关变化：实时更新会话中的工具列表与危险判定
    ref.listen(disabledToolsStoreProvider, (previous, next) {
      if (_disposed || _lastSnapshot == null) return;
      _reapplyToolState();
    });
    ref.listen(userRiskyToolsStoreProvider, (previous, next) {
      if (_disposed || _lastSnapshot == null) return;
      _reapplyToolState();
    });

    Future.microtask(_initializeSessions);
    return const AiChatRuntimeState();
  }

  void beginSessionInitialization() {
    _clearStreaming();
    state = state.copyWith(
      sessionInitState: AiSessionInitState.initializing,
      error: null,
      lastResponseIssue: null,
      toolsSpec: null,
      toolExecutor: null,
    );
  }

  void markSessionReady() {
    state = state.copyWith(
      sessionInitState: AiSessionInitState.ready,
      error: null,
      lastResponseIssue: null,
    );
  }

  void markSessionInitFailed(String message) {
    _clearStreaming();
    state = state.copyWith(
      sessionInitState: AiSessionInitState.failed,
      error: message,
      lastResponseIssue: AiResponseIssue.toolInitError,
      isStreaming: false,
      toolsSpec: null,
      toolExecutor: null,
    );
  }

  void applyEnvironmentSnapshot(AiChatEnvironmentSnapshot snapshot) {
    state = state.copyWith(
      systemPrompt: snapshot.systemPrompt,
      environmentVersion: snapshot.environmentVersion,
      sessionInitState: snapshot.sessionInitState,
      error: snapshot.error,
      lastResponseIssue: snapshot.sessionInitState == AiSessionInitState.failed
          ? AiResponseIssue.toolInitError
          : null,
      toolsSpec: snapshot.toolsSpec,
      toolExecutor: snapshot.toolExecutor,
      toolDefinitions: snapshot.toolDefinitions,
      sessionContext: state.sessionContext.copyWith(
        sessionRules: _buildSessionRules(),
      ),
    );
    _lastSnapshot = snapshot;
    final previous = _environment;
    _environment = _standardEnvironment(snapshot);
    state = state.copyWith(toolDefinitions: _environment!.toolDefinitions);
    if (!_environmentsEquivalent(previous, _environment)) {
      unawaited(_attachSession());
    }
  }

  AiChatSessionEnvironment _standardEnvironment(
    AiChatEnvironmentSnapshot snapshot,
  ) {
    final apiType =
        ref.read(aiConfigProvider).value?.apiType ?? AiApiType.openai;
    final tools =
        snapshot.toolsSpec?.buildToolsJson(apiType: apiType) ??
        const <Map<String, dynamic>>[];

    // 读取被禁用 + 用户自定义危险工具，合并到 toolDefinitions
    final configId = ref.read(aiConfigProvider).value?.id ?? '';
    final disabledTools =
        ref.read(disabledToolsStoreProvider)[configId] ?? <String>{};
    final userRisky =
        ref.read(userRiskyToolsStoreProvider)[configId] ?? <String, bool>{};
    final finalToolDefs = snapshot.toolDefinitions
        .map((d) {
          // 危险判定按工具独立计算：用户的明确选择完全覆盖系统默认。
          // 未配置用系统默认；配置 true/false 一律以用户为准，
          // 保证系统默认危险的工具也能被用户关闭。
          final effectiveRisky = userRisky[d.name] ?? (d.isRisky == true);
          return AiToolDefinition(
            name: d.name,
            description: d.description,
            descriptionEn: d.descriptionEn,
            parameters: d.parameters,
            isRisky: effectiveRisky,
          );
        })
        .toList(growable: false);

    return AiChatSessionEnvironment(
      id: 'reverse-${snapshot.scopeId}',
      scopeId: snapshot.scopeId,
      version: snapshot.environmentVersion,
      // 系统规则统一由 _buildSessionRules 组装：基础提示 + 计划模式约束，
      // 这样切换计划模式时无需重建环境快照即可生效。
      systemPrompt: _buildSessionRules(),
      tools: tools
          .map((raw) {
            final rawFunction = raw['function'];
            final function = rawFunction is Map
                ? Map<String, dynamic>.from(rawFunction)
                : Map<String, dynamic>.from(raw);
            final rawParameters =
                function['parameters'] ?? function['input_schema'];
            return standard.AiToolSpec(
              name: function['name']?.toString() ?? '',
              description: function['description']?.toString() ?? '',
              inputSchema: rawParameters is Map
                  ? Map<String, Object?>.from(rawParameters)
                  : const <String, Object?>{},
            );
          })
          .where(
            (tool) =>
                tool.name.isNotEmpty && !disabledTools.contains(tool.name),
          )
          .toList(growable: false),
      toolExecutor: snapshot.toolExecutor == null
          ? null
          : _LegacyStandardToolExecutor(snapshot.toolExecutor!),
      toolDefinitions: finalToolDefs,
    );
  }

  /// 工具开关变化时重新应用环境
  void _reapplyToolState() {
    final snapshot = _lastSnapshot;
    if (snapshot == null || _disposed) return;
    final previous = _environment;
    _environment = _standardEnvironment(snapshot);
    state = state.copyWith(toolDefinitions: _environment!.toolDefinitions);
    if (!_environmentsEquivalent(previous, _environment)) {
      unawaited(_attachSession());
    }
  }

  /// 判断工具列表与风险设置是否都保持一致。
  bool _environmentsEquivalent(
    AiChatSessionEnvironment? left,
    AiChatSessionEnvironment? right,
  ) {
    if (identical(left, right)) return true;
    if (left == null || right == null) return false;
    if (left.version != right.version || left.scopeId != right.scopeId) {
      return false;
    }
    if (left.toolDefinitions.length != right.toolDefinitions.length) {
      return false;
    }
    for (var index = 0; index < left.toolDefinitions.length; index++) {
      final before = left.toolDefinitions[index];
      final after = right.toolDefinitions[index];
      if (before.name != after.name || before.isRisky != after.isRisky) {
        return false;
      }
    }
    final leftNames = left.tools.map((t) => t.name).toSet();
    final rightNames = right.tools.map((t) => t.name).toSet();
    return leftNames.length == rightNames.length &&
        leftNames.containsAll(rightNames);
  }

  Future<void> _initializeSessions() async {
    try {
      final config = await ref.read(aiConfigProvider.future);
      if (_disposed || !ref.mounted) return;
      await _migrateLegacySessions(config);
      final sessions = await getSessionsAsync();
      if (_disposed || !ref.mounted || sessions.isEmpty) return;
      state = state.copyWith(
        currentSessionId: null,
        standardMessages: const [],
        viewMessages: const [],
        visibleMessageCount: 10,
        hasOlderMessages: false,
        sessionContext: AiChatSessionContext(sessionRules: _buildSessionRules()),
        contextStats: const AiChatContextStats(),
        contextVersion: AiChatSessionContext.currentVersion,
      );
    } catch (error) {
      if (_disposed || !ref.mounted) return;
      state = state.copyWith(error: 'AI 会话加载失败：$error', isStreaming: false);
    }
  }

  Future<List<AiChatSessionView>> getSessionsAsync() async {
    // 在任何异步 gap 之前捕获依赖。调用方通常是 ref.read(...notifier)，
    // 不会建立订阅，autoDispose 会在下一帧回收 provider；此后访问 ref 或
    // state 都会抛 "Cannot use the Ref ... after it has been disposed"。
    // 仓库实例已在销毁前取出，继续查询本身是安全的，因此这里不中途返回，
    // 否则会把“provider 被回收”误判成“该应用暂无 AI 会话”。
    final config = ref.read(aiConfigProvider).value;
    final repository = ref.read(aiConversationRepositoryV2Provider);
    if (config != null) await _migrateLegacySessions(config);
    final conversations = <standard.AiConversation>[];
    AiConversationCursor? cursor;
    while (true) {
      final page = await repository.getConversations(
        before: cursor,
        limit: 100,
      );
      conversations.addAll(page);
      if (page.length < 100) break;
      final last = page.last;
      cursor = AiConversationCursor(updatedAt: last.updatedAt, id: last.id);
    }
    final sessions =
        conversations
            .where((conversation) => conversation.scopeId == packageName)
            .map(
              (conversation) => AiChatSessionView(
                id: conversation.id,
                name: conversation.title,
                scopeId: packageName,
                updatedAt: conversation.updatedAt.toLocal(),
              ),
            )
            .toList(growable: true)
          ..sort((left, right) => right.updatedAt.compareTo(left.updatedAt));
    if (!_disposed) {
      state = state.copyWith(
        sessions: List<AiChatSessionView>.unmodifiable(sessions),
      );
    }
    return sessions;
  }

  List<AiChatSessionView> getSessions() => state.sessions;

  Future<void> switchSession(String sessionId) async {
    if (sessionId == state.currentSessionId) return;
    final conversation = await ref
        .read(aiConversationRepositoryV2Provider)
        .getConversation(sessionId);
    if (conversation == null || conversation.scopeId != packageName) {
      state = state.copyWith(error: '会话不存在或不属于当前逆向目标');
      return;
    }
    final previousId = state.currentSessionId;
    final previousJob = _jobs[previousId];
    _clearStreaming();
    state = state.copyWith(
      currentSessionId: sessionId,
      standardMessages: const [],
      viewMessages: const [],
      visibleMessageCount: 10,
      hasOlderMessages: false,
      error: null,
      isStreaming: false,
      lastResponseIssue: null,
      sessionContext: AiChatSessionContext(sessionRules: _buildSessionRules()),
      contextStats: const AiChatContextStats(),
      contextVersion: AiChatSessionContext.currentVersion,
    );
    // 旧会话若仍在后台接收/等待审批，转为列表角标继续提示用户。
    if (previousJob != null) {
      _publishJobStatus(previousId!, previousJob.status);
    }
    await _ensureJob(sessionId);
    final job = _jobs[sessionId];
    if (job != null) {
      // 回放实时状态时会按实际阶段刷新角标（完成态在此视为已读）。
      _applySessionState(job.last);
    } else {
      // 执行体尚未建立（环境未就绪）：清掉旧的「已完成」等残留角标。
      _publishJobStatus(sessionId, AiSessionJobStatus.idle);
    }
  }

  /// 环境/配置变化时重建当前会话的执行体；其它会话的后台 job 保持不动。
  Future<void> _attachSession() async {
    final sessionId = state.currentSessionId;
    if (_disposed || sessionId == null || _environment == null) return;
    final existing = _jobs.remove(sessionId);
    await existing?.subscription?.cancel();
    await existing?.controller.close();
    await _ensureJob(sessionId);
    final job = _jobs[sessionId];
    if (job != null) _applySessionState(job.last);
  }

  /// 取得（必要时创建）指定会话的执行体。存在即复用，绝不打断其它会话。
  Future<void> _ensureJob(String sessionId) async {
    if (_disposed) return;
    final environment = _environment;
    if (environment == null) return;
    final existing = _jobs[sessionId];
    if (existing != null) {
      existing.lastTouched = DateTime.now();
      return;
    }
    _evictIdleJobsIfNeeded();

    final AiChatSessionController controller;
    try {
      controller = AiChatSessionController(
        conversationId: sessionId,
        catalogRepository: ref.read(aiCatalogRepositoryProvider),
        conversationRepository: ref.read(aiConversationRepositoryV2Provider),
        startRun: ref.read(aiChatOrchestratorProvider).start,
        idFactory: const Uuid().v4,
        environment: environment,
        onContextAssembled: _handleContextAssembled,
      );
    } catch (error) {
      _failJobInit(sessionId, error);
      return;
    }
    final job = _SessionJob(controller: controller);
    _jobs[sessionId] = job;
    job.subscription = controller.states.listen(_applySessionState);
    try {
      await controller.initialize();
      if (!identical(_jobs[sessionId], job)) {
        // 初始化期间该 job 已被替换或删除。
        await controller.close();
        return;
      }
      job.ready = true;
      _applySessionState(controller.state);
    } catch (error) {
      if (!identical(_jobs[sessionId], job)) {
        await controller.close();
        return;
      }
      _jobs.remove(sessionId);
      await controller.close();
      _failJobInit(sessionId, error);
    }
  }

  void _failJobInit(String sessionId, Object error) {
    if (_disposed || sessionId != state.currentSessionId) return;
    state = state.copyWith(
      error: '标准 AI 会话初始化失败：$error',
      isStreaming: false,
      lastResponseIssue: AiResponseIssue.toolInitError,
    );
  }

  /// 写入当前会话真实的上下文状态：组装统计（token 预算/裁剪/参与层）
  /// 与从消息派生的工具轨迹、任务状态，供控制台可视化。
  void _handleContextAssembled(
    String conversationId,
    AiChatSessionContext context,
  ) {
    if (_disposed || conversationId != state.currentSessionId) return;
    if (_sameContext(state.sessionContext, context)) return;
    state = state.copyWith(
      sessionContext: context,
      contextStats: context.stats,
      contextVersion: context.version,
    );
  }

  /// 上下文状态逐字段比较成本高，这里先用字段级浅比较做前置短路，
  /// 仅在无法判定相等时，才以持久化 JSON 作为等价性基准兜底，
  /// 避免无变化时的重复全量 encode。
  static bool _sameContext(
    AiChatSessionContext left,
    AiChatSessionContext right,
  ) {
    if (identical(left, right)) return true;
    if (left.version == right.version &&
        left.sessionRules == right.sessionRules &&
        left.migratedFromLegacySummary == right.migratedFromLegacySummary &&
        identical(left.pinnedContext, right.pinnedContext) &&
        identical(left.sessionMemory, right.sessionMemory) &&
        identical(left.taskState, right.taskState) &&
        identical(left.recentMessages, right.recentMessages) &&
        identical(left.toolTrace, right.toolTrace) &&
        identical(left.checkpoint, right.checkpoint) &&
        identical(left.stats, right.stats)) {
      return true;
    }
    return jsonEncode(left.toStorageJson()) ==
        jsonEncode(right.toStorageJson());
  }

  void _applySessionState(AiChatSessionState next) {
    if (_disposed) return;
    final job = _jobs[next.conversationId];
    if (job == null) return;

    job.last = next;
    final derived = _jobStatusOf(next, job.status);

    // 后台会话不在视图内：只维护列表角标，不做任何渲染。
    if (next.conversationId != state.currentSessionId) {
      if (derived != job.status) {
        job.status = derived;
        _publishJobStatus(next.conversationId, derived);
      }
      return;
    }
    // 当前会话正被查看：完成态即时视为已读，不残留「已完成」角标；
    // 其余状态（接收中/待审批/失败）如实记录，并同步到列表角标。
    job.status = derived == AiSessionJobStatus.completed
        ? AiSessionJobStatus.idle
        : derived;
    _publishJobStatus(next.conversationId, job.status);

    final snapshot = next.runSnapshot;
    final sourceUnchanged =
        next.conversationId == _mappedConversationId &&
        identical(next.messages, _mappedSource) &&
        next.phase == _mappedPhase &&
        next.activeAssistantMessageId == _mappedStreamingId;

    AiChatViewMessage? streaming;
    if (snapshot != null) {
      final id = next.activeAssistantMessageId ?? 'standard-streaming';
      streaming = _viewMapper.mapStreaming(messageId: id, snapshot: snapshot);
      // 正文通过独立流驱动气泡，状态层无需逐 token 重建。
      _pushStreaming(streaming.content);
      _pushThinking(snapshot.reasoning.isNotEmpty && snapshot.text.isEmpty);

      // 消息、阶段、流式消息都没变，且除正文外没有可视变化：
      // 直接跳过 state 更新，避免每个 token 触发整棵子树重建。
      if (sourceUnchanged && _sameStreamingVisual(_cachedStreaming, streaming)) {
        return;
      }
    } else if (sourceUnchanged) {
      // 无活跃 run 且消息/阶段都没变，只需确保流式通道已清空。
      _clearStreaming();
      return;
    }

    // 展示列表：消息未变时复用缓存（跳过全量 mapHistory），再把最新的
    // 流式消息写回对应位置。两处都复制成可增长列表，便于就地替换。
    final display = sourceUnchanged
        ? List<AiChatViewMessage>.of(
            _displayCache ?? const <AiChatViewMessage>[],
          )
        : List<AiChatViewMessage>.of(
            _viewMapper.mapHistory(next.messages, phase: next.phase),
          );
    if (streaming != null) {
      final index = display.indexWhere((message) => message.id == streaming!.id);
      if (index < 0) {
        display.add(streaming);
      } else {
        display[index] = streaming;
      }
    }

    final streamingPhase =
        next.phase == AiChatSessionPhase.requesting ||
        next.phase == AiChatSessionPhase.streaming ||
        next.phase == AiChatSessionPhase.cancelling ||
        next.phase == AiChatSessionPhase.awaitingToolApproval ||
        next.phase == AiChatSessionPhase.awaitingUserAnswer;
    if (!streamingPhase && snapshot == null) _clearStreaming();

    // 刷新缓存供下一个 token 复用。
    _mappedConversationId = next.conversationId;
    _mappedSource = next.messages;
    _mappedPhase = next.phase;
    _mappedStreamingId = next.activeAssistantMessageId;
    _cachedStreaming = streaming;
    final viewMessages = List<AiChatViewMessage>.unmodifiable(display);
    _displayCache = viewMessages;

    state = state.copyWith(
      sessions: _sessionsIfChanged(next.conversation),
      standardMessages: List<standard.AiMessage>.unmodifiable(next.messages),
      viewMessages: viewMessages,
      hasOlderMessages: next.hasOlderMessages,
      isStreaming: streamingPhase,
      error: next.failure == null
          ? null
          : LegacyAiConversationMigrator.describeAiFailure(next.failure!),
      lastResponseIssue: _issueFor(next.failure),
      // 带图片的请求失败时提示用户配置该模型的图片能力，
      // 让用户能从错误本身直接完成配置，而不是整轮对话作废。
      visionConfigPromptPending:
          next.failure != null &&
          next.failure!.code != standard.AiFailureCode.cancelled &&
          _lastSendHadImage,
      pendingQuestion: next.isAwaitingUserAnswer
          ? _sessionController?.pendingQuestion
          : null,
    );
  }

  /// 就地替换会话标题，保持列表顺序不变（重命名不改变更新时间）。
  void _replaceSessionTitle(String sessionId, String title) {
    final index = state.sessions.indexWhere((item) => item.id == sessionId);
    if (index < 0) return;
    final existing = state.sessions[index];
    if (existing.name == title) return;
    final sessions = List<AiChatSessionView>.from(state.sessions);
    sessions[index] = AiChatSessionView(
      id: existing.id,
      name: title,
      scopeId: existing.scopeId,
      updatedAt: existing.updatedAt,
    );
    state = state.copyWith(sessions: List.unmodifiable(sessions));
  }

  /// 会话列表仅在名称或更新时间变化时才重建，避免流式期间逐 token 排序。
  List<AiChatSessionView> _sessionsIfChanged(
    standard.AiConversation? conversation,
  ) {
    if (conversation == null) return state.sessions;
    final updatedAt = conversation.updatedAt.toLocal();
    final index = state.sessions.indexWhere(
      (item) => item.id == conversation.id,
    );
    if (index >= 0) {
      final existing = state.sessions[index];
      if (existing.name == conversation.title &&
          existing.updatedAt == updatedAt) {
        return state.sessions;
      }
    }
    final sessions = List<AiChatSessionView>.from(state.sessions);
    final mapped = AiChatSessionView(
      id: conversation.id,
      name: conversation.title,
      scopeId: packageName,
      updatedAt: updatedAt,
    );
    if (index < 0) {
      sessions.add(mapped);
    } else {
      sessions[index] = mapped;
    }
    sessions.sort((left, right) => right.updatedAt.compareTo(left.updatedAt));
    return List<AiChatSessionView>.unmodifiable(sessions);
  }

  /// 判断两条流式视图消息在“除正文以外”的可视信息上是否一致。
  /// 正文由独立流驱动；只有工具轨迹、错误态、传输轨迹等元信息变化时，
  /// 才必须重建展示列表。
  static bool _sameStreamingVisual(
    AiChatViewMessage? previous,
    AiChatViewMessage next,
  ) {
    if (previous == null) return false;
    if (identical(previous, next)) return true;
    return previous.id == next.id &&
        previous.isError == next.isError &&
        previous.errorHint == next.errorHint &&
        previous.transportTrace == next.transportTrace &&
        _sameToolInvocations(previous.toolInvocations, next.toolInvocations);
  }

  static bool _sameToolInvocations(
    List<AiToolInvocationView> left,
    List<AiToolInvocationView> right,
  ) {
    if (identical(left, right)) return true;
    if (left.length != right.length) return false;
    for (var i = 0; i < left.length; i++) {
      final a = left[i];
      final b = right[i];
      if (a.callId != b.callId ||
          a.status != b.status ||
          a.argumentsJson != b.argumentsJson ||
          a.resultContent != b.resultContent) {
        return false;
      }
    }
    return true;
  }

  /// 由会话阶段推导后台角标状态。[previous] 用于识别「运行结束」这一迁移：
  /// 从接收/待处理回到 ready 视为「已完成」。
  static AiSessionJobStatus _jobStatusOf(
    AiChatSessionState next,
    AiSessionJobStatus previous,
  ) {
    switch (next.phase) {
      case AiChatSessionPhase.loading:
      case AiChatSessionPhase.requesting:
      case AiChatSessionPhase.streaming:
      case AiChatSessionPhase.cancelling:
        return AiSessionJobStatus.running;
      case AiChatSessionPhase.awaitingToolApproval:
        return AiSessionJobStatus.awaitingApproval;
      case AiChatSessionPhase.awaitingUserAnswer:
        return AiSessionJobStatus.awaitingAnswer;
      case AiChatSessionPhase.failed:
        return AiSessionJobStatus.failed;
      case AiChatSessionPhase.ready:
        if (previous == AiSessionJobStatus.running ||
            previous == AiSessionJobStatus.awaitingApproval ||
            previous == AiSessionJobStatus.awaitingAnswer) {
          return AiSessionJobStatus.completed;
        }
        return previous;
    }
  }

  static bool _isBusyStatus(AiSessionJobStatus status) =>
      status == AiSessionJobStatus.running ||
      status == AiSessionJobStatus.awaitingApproval ||
      status == AiSessionJobStatus.awaitingAnswer;

  /// 把某个会话的执行态写入 [AiChatRuntimeState.sessionJobs]，仅在真正变化时
  /// 通知。[AiSessionJobStatus.idle] 表示移除角标。
  ///
  /// 当前会话同样写入：抽屉是跨会话总览，正在接收的会话必须能在列表里看到
  /// 「加载中」动画，否则用户切走后无法判断哪个会话还在跑。
  void _publishJobStatus(String sessionId, AiSessionJobStatus status) {
    if (_disposed || !ref.mounted) return;
    final current = state.sessionJobs;
    final existing = current[sessionId];
    if (status == AiSessionJobStatus.idle) {
      if (existing == null) return;
      final next = Map<String, AiSessionJobStatus>.of(current)
        ..remove(sessionId);
      state = state.copyWith(sessionJobs: next);
      return;
    }
    if (existing == status) return;
    final next = Map<String, AiSessionJobStatus>.of(current)
      ..[sessionId] = status;
    state = state.copyWith(sessionJobs: next);
  }

  /// 活跃 job 达到上限时，关闭最久未访问且处于 idle 的会话执行体。
  /// 全部忙碌时不淘汰（允许临时超出），以免打断正在接收的会话。
  void _evictIdleJobsIfNeeded() {
    if (_jobs.length < _maxJobs) return;
    String? victimId;
    DateTime? oldest;
    for (final entry in _jobs.entries) {
      if (entry.key == state.currentSessionId) continue;
      if (entry.value.status != AiSessionJobStatus.idle) continue;
      final touched = entry.value.lastTouched;
      if (oldest == null || touched.isBefore(oldest)) {
        oldest = touched;
        victimId = entry.key;
      }
    }
    if (victimId == null) return;
    final victim = _jobs.remove(victimId);
    unawaited(victim?.subscription?.cancel());
    unawaited(victim?.controller.close());
  }

  AiResponseIssue? _issueFor(standard.AiFailure? failure) {
    if (failure == null || failure.code == standard.AiFailureCode.cancelled) {
      return null;
    }
    return switch (failure.code) {
      standard.AiFailureCode.protocolMalformed => AiResponseIssue.parseError,
      standard.AiFailureCode.protocolTruncated =>
        AiResponseIssue.partialResponse,
      _ => AiResponseIssue.networkError,
    };
  }

  void loadMore() {
    if (state.visibleMessageCount < state.viewMessages.length) {
      state = state.copyWith(
        visibleMessageCount: (state.visibleMessageCount + 10).clamp(
          0,
          state.viewMessages.length,
        ),
      );
      return;
    }
    if (state.hasOlderMessages && _sessionReady) {
      unawaited(_loadOlderMessages());
    }
  }

  Future<void> _loadOlderMessages() async {
    try {
      await _sessionController?.loadOlderMessages();
      if (_disposed) return;
      state = state.copyWith(
        visibleMessageCount: (state.visibleMessageCount + 10).clamp(
          0,
          state.viewMessages.length,
        ),
      );
    } catch (error) {
      if (!_disposed) state = state.copyWith(error: '加载历史消息失败：$error');
    }
  }

  Future<void> createSession(String name) async {
    final config = ref.read(aiConfigProvider).value;
    if (config == null) {
      state = state.copyWith(error: 'AI 配置未加载');
      return;
    }
    await _migrateLegacySessions(config);
    final assistantId = 'legacy-assistant-${config.id}';
    final assistant = await ref
        .read(aiCatalogRepositoryProvider)
        .getAssistant(assistantId);
    if (assistant == null) {
      state = state.copyWith(error: '标准 AI 配置尚未就绪，无法创建会话');
      return;
    }
    final now = DateTime.now();
    final id = const Uuid().v4();
    final title = name.trim().isEmpty ? assistant.name : name.trim();
    await ref
        .read(aiConversationRepositoryV2Provider)
        .saveConversation(
          standard.AiConversation(
            id: id,
            title: title,
            assistantId: assistantId,
            environmentId: 'general',
            scopeId: packageName,
            createdAt: now.toUtc(),
            updatedAt: now.toUtc(),
          ),
        );
    state = state.copyWith(
      currentSessionId: id,
      sessions: [
        AiChatSessionView(
          id: id,
          name: title,
          scopeId: packageName,
          updatedAt: now,
        ),
        ...state.sessions,
      ],
      standardMessages: const [],
      viewMessages: const [],
      visibleMessageCount: 10,
      hasOlderMessages: false,
      error: null,
      isStreaming: false,
      lastResponseIssue: null,
      sessionContext: AiChatSessionContext(sessionRules: _buildSessionRules()),
      contextStats: const AiChatContextStats(),
      contextVersion: AiChatSessionContext.currentVersion,
    );
    await _attachSession();
  }

  /// 组合当前生效的会话系统规则：基础系统提示 + 计划模式约束 + 问答模式约束。
  String _buildSessionRules() {
    return AiAskPrompt.systemRules(
      baseRules: AiPlanPrompt.systemRules(
        baseRules: state.systemPrompt ?? '',
        enabled: state.planModeEnabled,
        isZh: _resolveIsZh(),
      ),
      enabled: state.askModeEnabled,
      isZh: _resolveIsZh(),
    );
  }

  /// 切换计划模式：更新系统规则，并让当前会话在下一轮请求中生效。
  /// 计划约束只进入系统规则，不拼进用户消息，因此不会显示在对话气泡里。
  Future<void> setPlanMode(bool enabled) async {
    if (_disposed || state.planModeEnabled == enabled) return;
    state = state.copyWith(planModeEnabled: enabled);
    await _refreshSessionRules();
  }

  /// 切换问答模式：更新系统规则，并让当前会话在下一轮请求中生效。
  /// 与计划模式一致，约束只走系统规则，不污染用户消息与气泡。
  Future<void> setAskMode(bool enabled) async {
    if (_disposed || state.askModeEnabled == enabled) return;
    state = state.copyWith(askModeEnabled: enabled);
    await _refreshSessionRules();
  }

  /// 重建系统规则并重挂会话；_attachSession 用的是缓存的 _environment，
  /// 这里必须同步重建，否则新的系统规则不会进入下一轮请求。
  Future<void> _refreshSessionRules() async {
    state = state.copyWith(
      sessionContext: AiChatSessionContext(sessionRules: _buildSessionRules()),
      contextVersion: AiChatSessionContext.currentVersion,
    );
    final snapshot = _lastSnapshot;
    if (snapshot != null) {
      _environment = _standardEnvironment(snapshot);
    }
    await _attachSession();
  }

  Future<void> send(
    String text, {
    List<String> skills = const <String>[],
  }) async {
    if (text.trim().isEmpty) return;
    // 问答模式挂起期间，输入框内容即用户对该问题的自由作答，
    // 直接回灌给挂起的本轮，而不是开启新的一轮请求。
    if (state.pendingQuestion != null) {
      submitAnswer(<String>[text.trim()]);
      return;
    }
    // 只拦截「当前会话」正在执行的请求；其它会话的后台 job 不影响本会话发送。
    debugPrint(
      '[AiSend] session=${state.currentSessionId} '
      'job=${_currentJob?.status} ready=$_sessionReady '
      'init=${state.sessionInitState} streaming=${state.isStreaming}',
    );
    if (_isBusyStatus(_currentJob?.status ?? AiSessionJobStatus.idle)) {
      debugPrint('[AiSend] 被拦截：当前会话 job 仍处于 ${_currentJob?.status}');
      return;
    }
    if (state.currentSessionId == null) {
      // 建会话会首次打开数据库（可能触发迁移），失败必须提示，不能静默吞掉本轮发送。
      try {
        await createSession(
          '新对话 ${DateTime.now().hour}:${DateTime.now().minute}',
        );
      } catch (error, stack) {
        debugPrint('[AiSend] createSession 异常：$error\n$stack');
        if (!_disposed) {
          state = state.copyWith(
            error: '创建会话失败：$error',
            isStreaming: false,
            lastResponseIssue: AiResponseIssue.toolInitError,
          );
        }
        return;
      }
    }
    if (state.sessionInitState == AiSessionInitState.initializing) {
      state = state.copyWith(
        error: '逆向会话仍在初始化，请稍后再试。',
        lastResponseIssue: AiResponseIssue.toolInitError,
      );
      return;
    }
    if (state.sessionInitState == AiSessionInitState.failed) {
      state = state.copyWith(
        error: state.error ?? '逆向会话初始化失败，当前无法发送消息。',
        lastResponseIssue: AiResponseIssue.toolInitError,
      );
      return;
    }
    final controller = _readyController();
    if (controller == null) {
      debugPrint('[AiSend] 被拦截：controller 未就绪');
      return;
    }
    debugPrint('[AiSend] 开始 sendText');
    // 记录本轮是否带图片：若发送失败，需要提示用户为该模型配置图片能力，
    // 而不是让整轮对话无声作废。
    _lastSendHadImage = AiMultimodalMessageCodec.hasImageAttachments(text);
    // 关闭图片能力的模型，图片附件会在请求构造层被降级为文本占位。这里在发送
    // 前就判定出来，发送后提示用户「图片未真正送达」，避免误以为已经发出。
    final visionBlocked = _lastSendHadImage && !_currentModelAllowsVision();
    state = state.copyWith(visionConfigPromptPending: false);
    try {
      await controller.sendText(text, skills: skills);
      if (!_disposed && visionBlocked) {
        state = state.copyWith(visionConfigPromptPending: true);
      }
    } catch (error, stack) {
      debugPrint('[AiSend] sendText 异常：$error\n$stack');
      if (!_disposed) {
        state = state.copyWith(
          error: '消息发送失败：$error',
          isStreaming: false,
          lastResponseIssue: AiResponseIssue.networkError,
          visionConfigPromptPending: _lastSendHadImage,
        );
      }
    }
  }

  /// 当前模型是否声明支持图片输入。
  ///
  /// 仅读取已缓存的能力（[aiModelsV2Provider] 由快捷设置与配置页预加载），
  /// 未加载时按「不支持」处理：宁可不发图片，也不要因误发触发服务端拒绝。
  bool _currentModelAllowsVision() {
    final config = ref.read(aiConfigProvider).value;
    if (config == null) return false;
    final modelId = config.moduleName.trim();
    if (modelId.isEmpty) return false;
    final connectionId = 'legacy-connection-${config.id}';
    final models = ref.read(aiModelsV2Provider(connectionId)).value;
    if (models == null) return false;
    final model = models.where((item) => item.id == modelId).firstOrNull;
    return model?.capabilities.visionInput ?? false;
  }

  /// 用户确认「当前模型支持图片输入」或「不支持」后写回模型能力。
  ///
  /// 能力只存在于模型目录（[standard.AiModelDefinition]）里，因此这里基于
  /// 目录中的现有定义做 [standard.AiModelDefinition.copyWith]，既保留其它
  /// 能力与限制，又能让下一轮请求按新的能力判断。
  Future<void> markVisionCapability({required bool supported}) async {
    final config = ref.read(aiConfigProvider).value;
    if (config == null) return;
    final modelId = config.moduleName.trim();
    if (modelId.isEmpty) return;
    final connectionId = 'legacy-connection-${config.id}';
    final repository = ref.read(aiCatalogRepositoryProvider);
    final models = await repository.getModels(connectionId);
    final index = models.indexWhere((model) => model.id == modelId);
    if (index < 0) return;
    final current = models[index];
    final updated = current.copyWith(
      capabilities: current.capabilities.copyWith(visionInput: supported),
    );
    await ref.read(aiCatalogActionsV2Provider.notifier).saveModel(updated);
    if (!_disposed) {
      state = state.copyWith(visionConfigPromptPending: false);
    }
  }

  /// 用户忽略「配置图片能力」提示时复位标志。
  void dismissVisionConfigPrompt() {
    if (_disposed || !state.hasVisionConfigPrompt) return;
    state = state.copyWith(visionConfigPromptPending: false);
  }

  /// 去掉最近一条用户消息中的图片后重发，保留原有文字内容。
  ///
  /// 用于模型确实不支持图片的场景：用户不必重新组织文案，直接以纯文本
  /// 继续这一轮对话。
  Future<void> resendLastTurnWithoutImage() async {
    if (_isBusyStatus(_currentJob?.status ?? AiSessionJobStatus.idle)) return;
    final index = state.standardMessages.lastIndexWhere(
      (message) => message.role == standard.AiMessageRole.user,
    );
    if (index < 0) return;
    final original = state.standardMessages[index];
    final originalText = original.parts
        .whereType<standard.AiTextPart>()
        .map((part) => part.text)
        .join();
    final stripped = AiMultimodalMessageCodec.stripImageAttachments(
      originalText,
    );
    if (!AiMultimodalMessageCodec.hasImageAttachments(originalText)) return;
    if (stripped.trim().isEmpty) {
      if (!_disposed) {
        state = state.copyWith(visionConfigPromptPending: false);
      }
      return;
    }
    await editUserMessageAndResend(
      messageId: original.id,
      updatedText: stripped,
    );
  }

  Future<void> editUserMessageAndResend({
    required String messageId,
    required String updatedText,
  }) async {
    if (_isBusyStatus(_currentJob?.status ?? AiSessionJobStatus.idle)) return;
    final index = state.standardMessages.indexWhere(
      (message) =>
          message.id == messageId &&
          message.role == standard.AiMessageRole.user,
    );
    if (index < 0) return;
    final original = state.standardMessages[index];
    final originalText = original.parts
        .whereType<standard.AiTextPart>()
        .map((part) => part.text)
        .join();
    if (!AiMultimodalMessageCodec.canEditText(originalText)) return;
    final content = AiMultimodalMessageCodec.replaceUserText(
      originalText,
      updatedText,
    );
    if (content.trim().isEmpty) return;
    final controller = _readyController();
    if (controller == null) return;
    try {
      await controller.editUserMessageAndResend(
        messageId: messageId,
        updatedText: content,
      );
    } catch (error) {
      if (!_disposed) {
        state = state.copyWith(
          error: '消息发送失败：$error',
          lastResponseIssue: AiResponseIssue.networkError,
        );
      }
    }
  }

  Future<void> retryByMessageId(String messageId) async {
    if (_isBusyStatus(_currentJob?.status ?? AiSessionJobStatus.idle)) return;
    final controller = _readyController();
    if (controller == null) return;
    try {
      await controller.retryByMessageId(messageId, isZh: _resolveIsZh());
    } catch (error) {
      if (!_disposed) {
        state = state.copyWith(
          error: '重试失败：$error',
          lastResponseIssue: AiResponseIssue.networkError,
        );
      }
    }
  }

  Future<void> deleteMessage(String messageId) async {
    if (_isBusyStatus(_currentJob?.status ?? AiSessionJobStatus.idle)) return;
    final controller = _readyController();
    if (controller == null) return;
    try {
      await controller.deleteMessage(messageId);
    } catch (error) {
      if (!_disposed) {
        state = state.copyWith(error: '删除消息失败：$error');
      }
    }
  }

  Future<void> clearAssistantResponse(String messageId) async {
    if (_isBusyStatus(_currentJob?.status ?? AiSessionJobStatus.idle)) return;
    final controller = _readyController();
    if (controller == null) return;
    try {
      await controller.clearAssistantResponse(messageId);
    } catch (error) {
      if (!_disposed) state = state.copyWith(error: '清除回复失败：$error');
    }
  }

  Future<void> continueGeneration(String messageId) async {
    if (_isBusyStatus(_currentJob?.status ?? AiSessionJobStatus.idle)) return;
    final controller = _readyController();
    if (controller == null) return;
    try {
      await controller.continueGeneration(messageId, isZh: _resolveIsZh());
    } catch (error) {
      if (!_disposed) state = state.copyWith(error: '继续生成失败：$error');
    }
  }

  Future<void> retryLastTurn() async {
    if (_isBusyStatus(_currentJob?.status ?? AiSessionJobStatus.idle)) return;
    final controller = _readyController();
    if (controller == null) return;
    // 存在中断/失败的 assistant 轮次时，不回退会话，
    // 改为发送语言匹配的“继续”指令，基于中断前的上下文接续推进。
    final hasInterrupted = controller.state.messages.any(
      (message) =>
          message.role == standard.AiMessageRole.assistant &&
          (message.status == standard.AiMessageStatus.failed ||
              message.status == standard.AiMessageStatus.cancelled ||
              message.status == standard.AiMessageStatus.interrupted),
    );
    if (hasInterrupted) {
      try {
        await controller.continueFromInterruption(isZh: _resolveIsZh());
      } catch (error) {
        if (!_disposed) {
          state = state.copyWith(
            error: '重试失败：$error',
            lastResponseIssue: AiResponseIssue.networkError,
          );
        }
      }
      return;
    }
    if (!state.hasUserMessages) return;
    final lastUser = state.standardMessages.lastWhere(
      (message) => message.role == standard.AiMessageRole.user,
    );
    await retryByMessageId(lastUser.id);
  }

  /// 读取当前应用语言，用于生成语言匹配的“继续”指令。
  bool _resolveIsZh() => ref.read(localeProvider).languageCode == 'zh';

  Future<void> stopStreaming() async {
    // 只取消当前会话正在进行的请求；后台会话的流式由用户切进去后再自行停止。
    if (_currentJob?.status != AiSessionJobStatus.running) return;
    final controller = _readyController(showError: false);
    if (controller == null) {
      state = state.copyWith(
        error: '标准 AI 会话尚未就绪，当前没有可取消的请求。',
        isStreaming: false,
        lastResponseIssue: AiResponseIssue.toolInitError,
      );
      return;
    }
    controller.cancel();
  }

  /// 批准当前等待审批的工具调用
  void approvePendingTools() {
    final controller = _readyController(showError: false);
    controller?.approvePendingTools();
  }

  /// 拒绝当前等待审批的工具调用
  void rejectPendingTools() {
    final controller = _readyController(showError: false);
    controller?.rejectPendingTools();
  }

  /// 是否有等待审批的工具调用
  bool get hasPendingToolApproval =>
      _sessionController?.hasPendingToolApproval ?? false;

  /// 当前挂起等待用户作答的问题；为空表示没有待作答问题。
  AiQuestion? get pendingQuestion => _sessionController?.pendingQuestion;

  /// 用户提交作答，恢复本轮生成。
  void submitAnswer(List<String> answers) {
    final controller = _readyController(showError: false);
    controller?.submitAnswer(answers);
  }

  /// 重命名会话。存在活跃执行体时交给控制器处理：会话状态与持久层一起改，
  /// 避免后续一轮 run 完成时用旧标题回写覆盖；否则直接改持久层。
  Future<void> renameSession(String sessionId, String newTitle) async {
    final title = newTitle.trim();
    if (title.isEmpty) return;
    final repository = ref.read(aiConversationRepositoryV2Provider);
    final job = _jobs[sessionId];
    if (job != null && job.ready) {
      await job.controller.renameConversation(title);
    } else {
      final conversation = await repository.getConversation(sessionId);
      if (conversation == null || conversation.scopeId != packageName) {
        state = state.copyWith(error: '会话不存在或不属于当前逆向目标');
        return;
      }
      if (conversation.title == title) return;
      await repository.saveConversation(conversation.copyWith(title: title));
    }
    _replaceSessionTitle(sessionId, title);
  }

  Future<void> deleteSession(String sessionId) async {
    final job = _jobs[sessionId];
    // 后台会话同样不能被删除：正在接收/等待审批时删掉会打断执行体。
    if (job != null && _isBusyStatus(job.status)) {
      state = state.copyWith(error: '请先停止该会话的响应，再删除会话');
      return;
    }
    if (job != null) {
      _jobs.remove(sessionId);
      await job.subscription?.cancel();
      await job.controller.close();
    }
    _publishJobStatus(sessionId, AiSessionJobStatus.idle);
    await ref
        .read(aiConversationRepositoryV2Provider)
        .deleteConversation(sessionId);
    final remaining = List<AiChatSessionView>.from(state.sessions)
      ..removeWhere((session) => session.id == sessionId);
    if (state.currentSessionId != sessionId) {
      state = state.copyWith(sessions: List.unmodifiable(remaining));
      return;
    }
    if (remaining.isNotEmpty) {
      state = state.copyWith(sessions: List.unmodifiable(remaining));
      await switchSession(remaining.first.id);
      return;
    }
    _clearStreaming();
    state = state.copyWith(
      sessions: const [],
      currentSessionId: null,
      standardMessages: const [],
      viewMessages: const [],
      visibleMessageCount: 10,
      hasOlderMessages: false,
      isStreaming: false,
      error: null,
      lastResponseIssue: null,
      sessionContext: AiChatSessionContext(
        sessionRules: state.systemPrompt ?? '',
      ),
      contextStats: const AiChatContextStats(),
      contextVersion: AiChatSessionContext.currentVersion,
    );
  }

  Future<void> deleteHistory() async {
    final id = state.currentSessionId;
    if (id != null) await deleteSession(id);
  }

  Future<void> clear() async {
    await createSession('新对话 ${DateTime.now().hour}:${DateTime.now().minute}');
  }

  /// 把历史消息纳入可见窗口，使 [messageId] 所在的消息能够被渲染。
  ///
  /// 返回是否成功命中（未命中表示该消息不在当前已加载的会话消息中）。
  bool revealMessage(String messageId) {
    final index = state.viewMessages.indexWhere(
      (message) => message.id == messageId,
    );
    if (index < 0) return false;
    final required = state.viewMessages.length - index;
    if (required > state.visibleMessageCount) {
      state = state.copyWith(visibleMessageCount: required);
    }
    return true;
  }

  Future<String> testConnection(AiConfig config) {
    return ref.read(aiConnectionTestServiceProvider).test(config);
  }

  AiChatSessionController? _readyController({bool showError = true}) {
    final controller = _sessionController;
    if (_sessionReady && controller != null) return controller;
    if (showError) {
      state = state.copyWith(
        error: '标准 AI 会话尚未就绪，请重试会话初始化。',
        lastResponseIssue: AiResponseIssue.toolInitError,
      );
    }
    return null;
  }

  Future<void> _migrateLegacySessions(AiConfig config) async {
    if (_migratedPackages.contains(packageName)) return;
    // 同样在任何异步 gap 之前取齐依赖，迁移过程本身可能跨越 provider 的
    // 销毁时机（用户离开页面），之后再碰 ref 就会抛异常。
    final migration = ref.read(aiSystemMigrationProvider.future);
    final migrator = LegacyAiConversationMigrator(
      queryRepository: ref.read(aiChatQueryRepositoryProvider),
      catalogRepository: ref.read(aiCatalogRepositoryProvider),
      conversationRepository: ref.read(aiConversationRepositoryV2Provider),
    );
    await migration;
    await migrator.migratePackage(packageName: packageName, config: config);
    _migratedPackages.add(packageName);
  }

  void _pushStreaming(String content) {
    _lastStreamingContent = content;
    if (!_streamingContentController.isClosed) {
      _streamingContentController.add(content);
    }
  }

  void _pushThinking(bool value) {
    if (!_streamingThinkingController.isClosed) {
      _streamingThinkingController.add(value);
    }
  }

  void _clearStreaming() {
    _pushStreaming('');
    _pushThinking(false);
  }
}

/// 单个会话的后台执行体。与 Aisupass 的 `ChatController` 会话流同源：
/// 一个 notifier 内用 Map 管理多个会话控制器，切走一个会话不会打断它的接收。
class _SessionJob {
  _SessionJob({required this.controller});

  final AiChatSessionController controller;

  /// 控制器状态订阅，随 job 一起创建、随 job 一起取消。
  StreamSubscription<AiChatSessionState>? subscription;

  /// 最近一次会话状态快照，切回该会话时直接回放，避免空白帧。
  AiChatSessionState last = const AiChatSessionState(conversationId: '');

  /// 该会话的后台执行态，用于列表角标。
  AiSessionJobStatus status = AiSessionJobStatus.idle;

  /// 初始化完成，可接受发送、加载历史等操作。
  bool ready = false;

  /// 最近一次被访问（创建或切换进来）的时间，供 LRU 淘汰使用。
  DateTime lastTouched = DateTime.now();
}

class _LegacyStandardToolExecutor implements AiToolExecutor {
  const _LegacyStandardToolExecutor(this._delegate);

  final AiChatToolExecutorContract _delegate;

  @override
  Future<standard.AiToolResult> execute(
    standard.AiToolCall call, {
    AiToolProgress? onProgress,
  }) async {
    final result = await _delegate.execute(
      AiToolCall(
        id: call.id,
        name: call.name,
        arguments: Map<String, dynamic>.from(call.arguments),
      ),
      onProgress: onProgress,
    );
    return standard.AiToolResult(
      toolCallId: result.toolCallId,
      name: result.toolName,
      success: result.success,
      content: result.success ? result.content : result.errorContent,
    );
  }
}
