import 'dart:developer' show log;

import 'package:JsxposedX/core/network/api_exception.dart';
import 'package:JsxposedX/core/providers/pinia_provider.dart';
import 'package:JsxposedX/features/ai/data/datasources/builtin/ai_builtin_action_datasource.dart';
import 'package:JsxposedX/features/ai/data/repositories/builtin/ai_builtin_action_repository_impl.dart';
import 'package:JsxposedX/features/ai/domain/constants/builtin_ai_config.dart';
import 'package:JsxposedX/features/ai/domain/models/ai_model.dart';
import 'package:JsxposedX/features/ai/domain/models/ai_system_models.dart';
import 'package:JsxposedX/features/ai/domain/models/builtin/ai_builtin_group.dart';
import 'package:JsxposedX/features/ai/domain/repositories/builtin/ai_builtin_action_repository.dart';
import 'package:JsxposedX/features/ai/presentation/providers/builtin/ai_builtin_query_provider.dart';
import 'package:JsxposedX/features/ai/presentation/providers/builtin/builtin_stores.dart';
import 'package:JsxposedX/features/ai/presentation/providers/config/ai_config_action_provider.dart';
import 'package:JsxposedX/features/ai/presentation/providers/config/ai_config_query_provider.dart';
import 'package:JsxposedX/features/ai/presentation/providers/system/ai_system_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ai_builtin_action_provider.g.dart';

/// 内置面板的写入数据源。
@riverpod
AiBuiltinActionDatasource aiBuiltinActionDatasource(Ref ref) =>
    AiBuiltinActionDatasource();

/// 内置面板的写入仓储。
@riverpod
AiBuiltinActionRepository aiBuiltinActionRepository(Ref ref) =>
    AiBuiltinActionRepositoryImpl(
      datasource: ref.watch(aiBuiltinActionDatasourceProvider),
    );

/// 内置面板的写操作入口。
///
/// 登录令牌的存取、建密钥、把结果写进内置配置并设为当前项，都在这里收口；
/// 界面只负责渲染与回调，不直接碰数据源。
class AiBuiltinActions {
  const AiBuiltinActions({required Ref ref}) : _ref = ref;

  final Ref _ref;

  AiBuiltinActionRepository get _repository =>
      _ref.read(aiBuiltinActionRepositoryProvider);

  /// 读取本地保存的登录令牌，未登录时为空串。
  Future<String> readToken() async {
    final String token = await _ref
        .read(builtinSecureStoreProvider)
        .read<String>(builtinAiAuthTokenStorageKey, defaultValue: '');
    return token.trim();
  }

  /// 保存登录令牌。
  Future<void> saveToken(String token) async {
    final String trimmed = token.trim();
    if (trimmed.isEmpty) return;
    await _ref
        .read(builtinSecureStoreProvider)
        .write<String>(builtinAiAuthTokenStorageKey, trimmed);
  }

  /// 清除登录令牌，用于令牌失效后要求重新登录。
  Future<void> clearToken() async {
    await _ref
        .read(builtinSecureStoreProvider)
        .delete(builtinAiAuthTokenStorageKey);
  }

  /// 在面板上创建一把密钥，返回明文密钥。
  Future<String> createKey({
    required String token,
    required int groupId,
  }) {
    return _repository.createKey(
      token: token,
      name: _buildKeyName(),
      groupId: groupId,
    );
  }

  /// 用兑换码充值额度，成功后失效额度查询，让界面重新拉取余额。
  Future<void> redeemCode(String code) async {
    final String token = await readToken();
    await _repository.redeemCode(token: token, code: code);
    _ref.invalidate(builtinWalletProvider);
  }

  /// 把密钥、模型、协议与分组写进内置配置，并设为当前配置。
  ///
  /// 复用现有的 [AiConfigAction.saveConfiguration] 管线：分组的模型会写入
  /// Drift 目录，密钥由既有凭据存储加密落盘。分组三项只用于界面展示。
  Future<void> persist({
    required String apiKey,
    required String modelName,
    required AiBuiltinGroup group,
  }) async {
    final String trimmedModel = modelName.trim();
    if (trimmedModel.isEmpty) {
      throw const ApiException('请先选择一个模型');
    }

    final catalog = _ref.read(aiCatalogRepositoryProvider);
    final existing = await catalog.getAssistant(
      'legacy-assistant-$builtinAiConfigId',
    );

    await _ref.read(aiConfigActionProvider.notifier).saveConfiguration(
      config: buildBuiltinAiConfig(
        apiKey: apiKey,
        modelName: trimmedModel,
        apiType: group.apiType,
      ),
      models: <AiModel>[
        AiModel(
          id: trimmedModel,
          object: 'model',
          created: 0,
          ownedBy: '',
          supportedEndpointTypes: const <String>[],
        ),
      ],
      systemPrompt: existing?.systemPrompt,
      approvalMode:
          existing?.toolPolicy.approvalMode ?? AiToolApprovalMode.riskyOnly,
      maxToolRounds: existing?.toolPolicy.maxRounds ?? kDefaultMaxToolRounds,
      addToList: false,
    );

    await _writeGroup(group);
    _ref.invalidate(builtinStoredGroupNameProvider);
    _ref.invalidate(builtinStoredGroupIdProvider);
    _ref.invalidate(builtinStoredPlatformProvider);
  }

  /// 把内置配置已绑定的密钥换到另一个分组，密钥本身不变。
  ///
  /// 面板改分组需要密钥 id：本地只存明文密钥，因此先在密钥列表里按明文反查。
  /// 新分组不含当前模型时，退回该分组的第一个可用模型，并返回 `true`
  /// 让界面提示用户重新确认模型。
  Future<bool> changeGroup({required AiBuiltinGroup group}) async {
    final String token = (await readToken()).trim();
    if (token.isEmpty) {
      throw const ApiException('登录状态已失效，请先获取 Key');
    }

    final String apiKey = await _readApiKey();
    if (apiKey.isEmpty) {
      throw const ApiException('还没有密钥，请先获取 Key');
    }

    final int keyId = await _ref
        .read(aiBuiltinQueryRepositoryProvider)
        .findKeyId(token: token, key: apiKey);
    if (keyId <= 0) {
      throw const ApiException('面板上找不到这把密钥，请重新获取 Key');
    }

    await _repository.updateKeyGroup(
      token: token,
      keyId: keyId,
      groupId: group.id,
    );

    final current = await _ref.read(aiConfigProvider.future);
    final String currentModel = current.id == builtinAiConfigId
        ? current.moduleName.trim()
        : '';
    final bool modelKept =
        currentModel.isNotEmpty &&
        group.models.any((item) => item.name == currentModel);
    if (!modelKept && group.models.isEmpty) {
      throw const ApiException('该分组没有可用模型');
    }

    await persist(
      apiKey: apiKey,
      modelName: modelKept ? currentModel : group.models.first.name,
      group: group,
    );
    return !modelKept;
  }

  Future<String> _readApiKey() async {
    final String key = await _ref
        .read(piniaStorageLocalProvider)
        .getString(builtinApiKeyStorageKeyForId(builtinAiConfigId));
    return key.trim();
  }

  Future<void> _writeGroup(AiBuiltinGroup group) async {
    try {
      final prefs = _ref.read(builtinPreferencesProvider);
      await prefs.write<String>(
        builtinAiGroupIdStorageKey,
        group.id.toString(),
      );
      await prefs.write<String>(builtinAiGroupNameStorageKey, group.name);
      await prefs.write<String>(builtinAiPlatformStorageKey, group.platform);
    } catch (error, stackTrace) {
      _logGroupPersistFailure(error, stackTrace);
    }
  }

  /// 密钥默认名，带创建时间便于在面板上区分多把密钥。
  static String _buildKeyName() {
    final DateTime now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    return '$builtinAiConfigKeyNamePrefix-'
        '${now.year}${two(now.month)}${two(now.day)}'
        '-${two(now.hour)}${two(now.minute)}';
  }
}

/// 内置面板写操作入口的 Provider。
///
/// 用 `keepAlive` 保住 [Ref]，避免 `ref.read` 后立即销毁导致异步落盘失效。
@Riverpod(keepAlive: true)
AiBuiltinActions aiBuiltinActions(Ref ref) => AiBuiltinActions(ref: ref);

/// 仅在 debug 下记录分组写入失败，release 编译后整段消失。
void _logGroupPersistFailure(Object error, StackTrace stackTrace) {
  assert(() {
    log(
      'ai.builtin: 分组信息写入失败 ${error.runtimeType}',
      name: 'ai.builtin',
      stackTrace: stackTrace,
    );
    return true;
  }());
}