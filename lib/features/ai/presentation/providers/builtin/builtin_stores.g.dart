// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'builtin_stores.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 内置平台的非敏感键值存储（分组信息、模型名等）。

@ProviderFor(builtinPreferences)
final builtinPreferencesProvider = BuiltinPreferencesProvider._();

/// 内置平台的非敏感键值存储（分组信息、模型名等）。

final class BuiltinPreferencesProvider
    extends
        $FunctionalProvider<
          PreferencesStore,
          PreferencesStore,
          PreferencesStore
        >
    with $Provider<PreferencesStore> {
  /// 内置平台的非敏感键值存储（分组信息、模型名等）。
  BuiltinPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'builtinPreferencesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$builtinPreferencesHash();

  @$internal
  @override
  $ProviderElement<PreferencesStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PreferencesStore create(Ref ref) {
    return builtinPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PreferencesStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PreferencesStore>(value),
    );
  }
}

String _$builtinPreferencesHash() =>
    r'993627fa82ffb075b1635b0beff9ccc7290bd920';

/// 内置平台的敏感存储（登录令牌）。

@ProviderFor(builtinSecureStore)
final builtinSecureStoreProvider = BuiltinSecureStoreProvider._();

/// 内置平台的敏感存储（登录令牌）。

final class BuiltinSecureStoreProvider
    extends $FunctionalProvider<SecureStore, SecureStore, SecureStore>
    with $Provider<SecureStore> {
  /// 内置平台的敏感存储（登录令牌）。
  BuiltinSecureStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'builtinSecureStoreProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$builtinSecureStoreHash();

  @$internal
  @override
  $ProviderElement<SecureStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SecureStore create(Ref ref) {
    return builtinSecureStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SecureStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SecureStore>(value),
    );
  }
}

String _$builtinSecureStoreHash() =>
    r'3be84ab6722e8f51badb0f167c73991c35441327';
