import 'package:JsxposedX/core/storage/preferences_store.dart';
import 'package:JsxposedX/core/storage/secure_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'builtin_stores.g.dart';

/// 内置平台的非敏感键值存储（分组信息、模型名等）。
@riverpod
PreferencesStore builtinPreferences(Ref ref) => PreferencesStore();

/// 内置平台的敏感存储（登录令牌）。
@riverpod
SecureStore builtinSecureStore(Ref ref) {
  const storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  return SecureStore(storage: storage);
}