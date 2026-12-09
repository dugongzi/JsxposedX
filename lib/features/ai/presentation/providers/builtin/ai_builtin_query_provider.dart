import 'package:JsxposedX/features/ai/data/datasources/builtin/ai_builtin_query_datasource.dart';
import 'package:JsxposedX/features/ai/data/repositories/builtin/ai_builtin_query_repository_impl.dart';
import 'package:JsxposedX/features/ai/domain/constants/builtin_ai_config.dart';
import 'package:JsxposedX/features/ai/domain/models/builtin/ai_builtin_group.dart';
import 'package:JsxposedX/features/ai/domain/models/builtin/ai_builtin_wallet.dart';
import 'package:JsxposedX/features/ai/domain/repositories/builtin/ai_builtin_query_repository.dart';
import 'package:JsxposedX/features/ai/presentation/providers/builtin/builtin_stores.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ai_builtin_query_provider.g.dart';

/// 内置面板的只读数据源。
@riverpod
AiBuiltinQueryDatasource aiBuiltinQueryDatasource(Ref ref) =>
    AiBuiltinQueryDatasource();

/// 内置面板的只读仓储。
@riverpod
AiBuiltinQueryRepository aiBuiltinQueryRepository(Ref ref) =>
    AiBuiltinQueryRepositoryImpl(
      datasource: ref.watch(aiBuiltinQueryDatasourceProvider),
    );

/// 当前账号可见的分组（含模型清单），已按倍率升序排列。
///
/// [token] 为空时只取公开分组；登录页拿到令牌后按令牌取值。
@riverpod
Future<List<AiBuiltinGroup>> builtinGroups(Ref ref, {String token = ''}) {
  return ref.watch(aiBuiltinQueryRepositoryProvider).getVisibleGroups(
    token: token,
  );
}

/// 当前账号已有的密钥明文列表，供「使用已有密钥」选择。
@riverpod
Future<List<String>> builtinMyKeys(Ref ref, {String token = ''}) async {
  final String trimmed = token.trim();
  if (trimmed.isEmpty) return const <String>[];
  return ref.watch(aiBuiltinQueryRepositoryProvider).getMyKeys(token: trimmed);
}

/// 内置配置已绑定的分组名，未绑定时为空串。
@riverpod
Future<String> builtinStoredGroupName(Ref ref) async {
  final String raw = await ref
      .watch(builtinPreferencesProvider)
      .read<String>(builtinAiGroupNameStorageKey, defaultValue: '');
  return raw.trim();
}

/// 内置配置已绑定的分组 id，未绑定时为 0。
@riverpod
Future<int> builtinStoredGroupId(Ref ref) async {
  final String raw = await ref
      .watch(builtinPreferencesProvider)
      .read<String>(builtinAiGroupIdStorageKey, defaultValue: '');
  return int.tryParse(raw.trim()) ?? 0;
}

/// 内置配置已绑定的平台标识，未绑定时为空串。
@riverpod
Future<String> builtinStoredPlatform(Ref ref) async {
  final String raw = await ref
      .watch(builtinPreferencesProvider)
      .read<String>(builtinAiPlatformStorageKey, defaultValue: '');
  return raw.trim();
}

/// 内置面板账户的额度信息。
///
/// 登录令牌从安全存储读取；未登录或令牌失效时抛 `ApiException`，
/// 由界面展示失败态并提供重新登录入口。
@riverpod
Future<AiBuiltinWallet> builtinWallet(Ref ref) async {
  final AiBuiltinQueryRepository repository = ref.watch(
    aiBuiltinQueryRepositoryProvider,
  );
  final String token = (await ref
          .watch(builtinSecureStoreProvider)
          .read<String>(builtinAiAuthTokenStorageKey, defaultValue: ''))
      .trim();
  return repository.getWallet(token: token);
}