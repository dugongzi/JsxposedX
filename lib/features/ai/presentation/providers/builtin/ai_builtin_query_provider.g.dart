// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_builtin_query_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 内置面板的只读数据源。

@ProviderFor(aiBuiltinQueryDatasource)
final aiBuiltinQueryDatasourceProvider = AiBuiltinQueryDatasourceProvider._();

/// 内置面板的只读数据源。

final class AiBuiltinQueryDatasourceProvider
    extends
        $FunctionalProvider<
          AiBuiltinQueryDatasource,
          AiBuiltinQueryDatasource,
          AiBuiltinQueryDatasource
        >
    with $Provider<AiBuiltinQueryDatasource> {
  /// 内置面板的只读数据源。
  AiBuiltinQueryDatasourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiBuiltinQueryDatasourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiBuiltinQueryDatasourceHash();

  @$internal
  @override
  $ProviderElement<AiBuiltinQueryDatasource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AiBuiltinQueryDatasource create(Ref ref) {
    return aiBuiltinQueryDatasource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AiBuiltinQueryDatasource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AiBuiltinQueryDatasource>(value),
    );
  }
}

String _$aiBuiltinQueryDatasourceHash() =>
    r'e767b918d83502f2c9dae2adc32d39b12ef9835f';

/// 内置面板的只读仓储。

@ProviderFor(aiBuiltinQueryRepository)
final aiBuiltinQueryRepositoryProvider = AiBuiltinQueryRepositoryProvider._();

/// 内置面板的只读仓储。

final class AiBuiltinQueryRepositoryProvider
    extends
        $FunctionalProvider<
          AiBuiltinQueryRepository,
          AiBuiltinQueryRepository,
          AiBuiltinQueryRepository
        >
    with $Provider<AiBuiltinQueryRepository> {
  /// 内置面板的只读仓储。
  AiBuiltinQueryRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiBuiltinQueryRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiBuiltinQueryRepositoryHash();

  @$internal
  @override
  $ProviderElement<AiBuiltinQueryRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AiBuiltinQueryRepository create(Ref ref) {
    return aiBuiltinQueryRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AiBuiltinQueryRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AiBuiltinQueryRepository>(value),
    );
  }
}

String _$aiBuiltinQueryRepositoryHash() =>
    r'f12219f0d993e557548a6816bbd6dd38dceef240';

/// 当前账号可见的分组（含模型清单），已按倍率升序排列。
///
/// [token] 为空时只取公开分组；登录页拿到令牌后按令牌取值。

@ProviderFor(builtinGroups)
final builtinGroupsProvider = BuiltinGroupsFamily._();

/// 当前账号可见的分组（含模型清单），已按倍率升序排列。
///
/// [token] 为空时只取公开分组；登录页拿到令牌后按令牌取值。

final class BuiltinGroupsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AiBuiltinGroup>>,
          List<AiBuiltinGroup>,
          FutureOr<List<AiBuiltinGroup>>
        >
    with
        $FutureModifier<List<AiBuiltinGroup>>,
        $FutureProvider<List<AiBuiltinGroup>> {
  /// 当前账号可见的分组（含模型清单），已按倍率升序排列。
  ///
  /// [token] 为空时只取公开分组；登录页拿到令牌后按令牌取值。
  BuiltinGroupsProvider._({
    required BuiltinGroupsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'builtinGroupsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$builtinGroupsHash();

  @override
  String toString() {
    return r'builtinGroupsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<AiBuiltinGroup>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AiBuiltinGroup>> create(Ref ref) {
    final argument = this.argument as String;
    return builtinGroups(ref, token: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BuiltinGroupsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$builtinGroupsHash() => r'60af9f8a0cbf8ae46316c1cc15cf7e1ce6d10cf1';

/// 当前账号可见的分组（含模型清单），已按倍率升序排列。
///
/// [token] 为空时只取公开分组；登录页拿到令牌后按令牌取值。

final class BuiltinGroupsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<AiBuiltinGroup>>, String> {
  BuiltinGroupsFamily._()
    : super(
        retry: null,
        name: r'builtinGroupsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 当前账号可见的分组（含模型清单），已按倍率升序排列。
  ///
  /// [token] 为空时只取公开分组；登录页拿到令牌后按令牌取值。

  BuiltinGroupsProvider call({String token = ''}) =>
      BuiltinGroupsProvider._(argument: token, from: this);

  @override
  String toString() => r'builtinGroupsProvider';
}

/// 当前账号已有的密钥明文列表，供「使用已有密钥」选择。

@ProviderFor(builtinMyKeys)
final builtinMyKeysProvider = BuiltinMyKeysFamily._();

/// 当前账号已有的密钥明文列表，供「使用已有密钥」选择。

final class BuiltinMyKeysProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  /// 当前账号已有的密钥明文列表，供「使用已有密钥」选择。
  BuiltinMyKeysProvider._({
    required BuiltinMyKeysFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'builtinMyKeysProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$builtinMyKeysHash();

  @override
  String toString() {
    return r'builtinMyKeysProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    final argument = this.argument as String;
    return builtinMyKeys(ref, token: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BuiltinMyKeysProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$builtinMyKeysHash() => r'da4a7ae83ce0d78a755430f1236c419efa1e830f';

/// 当前账号已有的密钥明文列表，供「使用已有密钥」选择。

final class BuiltinMyKeysFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<String>>, String> {
  BuiltinMyKeysFamily._()
    : super(
        retry: null,
        name: r'builtinMyKeysProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 当前账号已有的密钥明文列表，供「使用已有密钥」选择。

  BuiltinMyKeysProvider call({String token = ''}) =>
      BuiltinMyKeysProvider._(argument: token, from: this);

  @override
  String toString() => r'builtinMyKeysProvider';
}

/// 内置配置已绑定的分组名，未绑定时为空串。

@ProviderFor(builtinStoredGroupName)
final builtinStoredGroupNameProvider = BuiltinStoredGroupNameProvider._();

/// 内置配置已绑定的分组名，未绑定时为空串。

final class BuiltinStoredGroupNameProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// 内置配置已绑定的分组名，未绑定时为空串。
  BuiltinStoredGroupNameProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'builtinStoredGroupNameProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$builtinStoredGroupNameHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return builtinStoredGroupName(ref);
  }
}

String _$builtinStoredGroupNameHash() =>
    r'4674ba9688922534314b57588ca5301c03ee04c2';

/// 内置配置已绑定的分组 id，未绑定时为 0。

@ProviderFor(builtinStoredGroupId)
final builtinStoredGroupIdProvider = BuiltinStoredGroupIdProvider._();

/// 内置配置已绑定的分组 id，未绑定时为 0。

final class BuiltinStoredGroupIdProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  /// 内置配置已绑定的分组 id，未绑定时为 0。
  BuiltinStoredGroupIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'builtinStoredGroupIdProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$builtinStoredGroupIdHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return builtinStoredGroupId(ref);
  }
}

String _$builtinStoredGroupIdHash() =>
    r'5e81babc40d8bb5a263328918186922cd22c328d';

/// 内置配置已绑定的平台标识，未绑定时为空串。

@ProviderFor(builtinStoredPlatform)
final builtinStoredPlatformProvider = BuiltinStoredPlatformProvider._();

/// 内置配置已绑定的平台标识，未绑定时为空串。

final class BuiltinStoredPlatformProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// 内置配置已绑定的平台标识，未绑定时为空串。
  BuiltinStoredPlatformProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'builtinStoredPlatformProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$builtinStoredPlatformHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return builtinStoredPlatform(ref);
  }
}

String _$builtinStoredPlatformHash() =>
    r'd3ce8ca951c63cea0c32f13f367ac50970769570';

/// 内置面板账户的额度信息。
///
/// 登录令牌从安全存储读取；未登录或令牌失效时抛 `ApiException`，
/// 由界面展示失败态并提供重新登录入口。

@ProviderFor(builtinWallet)
final builtinWalletProvider = BuiltinWalletProvider._();

/// 内置面板账户的额度信息。
///
/// 登录令牌从安全存储读取；未登录或令牌失效时抛 `ApiException`，
/// 由界面展示失败态并提供重新登录入口。

final class BuiltinWalletProvider
    extends
        $FunctionalProvider<
          AsyncValue<AiBuiltinWallet>,
          AiBuiltinWallet,
          FutureOr<AiBuiltinWallet>
        >
    with $FutureModifier<AiBuiltinWallet>, $FutureProvider<AiBuiltinWallet> {
  /// 内置面板账户的额度信息。
  ///
  /// 登录令牌从安全存储读取；未登录或令牌失效时抛 `ApiException`，
  /// 由界面展示失败态并提供重新登录入口。
  BuiltinWalletProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'builtinWalletProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$builtinWalletHash();

  @$internal
  @override
  $FutureProviderElement<AiBuiltinWallet> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<AiBuiltinWallet> create(Ref ref) {
    return builtinWallet(ref);
  }
}

String _$builtinWalletHash() => r'a9cc2d3e70c7c01e7ac31694f7a3c91a4ed4ab7b';
