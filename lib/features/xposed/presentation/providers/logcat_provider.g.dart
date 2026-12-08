// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logcat_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(Logcat)
final logcatProvider = LogcatProvider._();

final class LogcatProvider
    extends $NotifierProvider<Logcat, List<LogcatEntry>> {
  LogcatProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'logcatProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$logcatHash();

  @$internal
  @override
  Logcat create() => Logcat();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<LogcatEntry> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<LogcatEntry>>(value),
    );
  }
}

String _$logcatHash() => r'19b7e303b351a7a2cc6877d1076b60225cfa0492';

abstract class _$Logcat extends $Notifier<List<LogcatEntry>> {
  List<LogcatEntry> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<LogcatEntry>, List<LogcatEntry>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<LogcatEntry>, List<LogcatEntry>>,
              List<LogcatEntry>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
