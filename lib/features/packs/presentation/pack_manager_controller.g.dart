// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pack_manager_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Shared HTTP client used exclusively for downloading static manifest and
/// offline data packs (zero analytics or telemetry interceptors).

@ProviderFor(packsDio)
final packsDioProvider = PacksDioProvider._();

/// Shared HTTP client used exclusively for downloading static manifest and
/// offline data packs (zero analytics or telemetry interceptors).

final class PacksDioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  /// Shared HTTP client used exclusively for downloading static manifest and
  /// offline data packs (zero analytics or telemetry interceptors).
  PacksDioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'packsDioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$packsDioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return packsDio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$packsDioHash() => r'0670b732357d3da2c0b641140e5d3a1d34c2e495';

/// Domain repository provider for offline data packs.

@ProviderFor(packRepository)
final packRepositoryProvider = PackRepositoryProvider._();

/// Domain repository provider for offline data packs.

final class PackRepositoryProvider
    extends $FunctionalProvider<PackRepository, PackRepository, PackRepository>
    with $Provider<PackRepository> {
  /// Domain repository provider for offline data packs.
  PackRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'packRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$packRepositoryHash();

  @$internal
  @override
  $ProviderElement<PackRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PackRepository create(Ref ref) {
    return packRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PackRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PackRepository>(value),
    );
  }
}

String _$packRepositoryHash() => r'14f592febfa89818b4e7c5a2349fc384fbdcb068';

/// Controller coordinating manifest refreshes, active downloads, integrity
/// checks, and deletions for the Offline Data Pack Manager.

@ProviderFor(PackManagerController)
final packManagerControllerProvider = PackManagerControllerProvider._();

/// Controller coordinating manifest refreshes, active downloads, integrity
/// checks, and deletions for the Offline Data Pack Manager.
final class PackManagerControllerProvider
    extends $AsyncNotifierProvider<PackManagerController, PackManagerState> {
  /// Controller coordinating manifest refreshes, active downloads, integrity
  /// checks, and deletions for the Offline Data Pack Manager.
  PackManagerControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'packManagerControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$packManagerControllerHash();

  @$internal
  @override
  PackManagerController create() => PackManagerController();
}

String _$packManagerControllerHash() =>
    r'6a443f10207bd66b8ce3f1e8c10f943fde149988';

/// Controller coordinating manifest refreshes, active downloads, integrity
/// checks, and deletions for the Offline Data Pack Manager.

abstract class _$PackManagerController
    extends $AsyncNotifier<PackManagerState> {
  FutureOr<PackManagerState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<PackManagerState>, PackManagerState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<PackManagerState>, PackManagerState>,
              AsyncValue<PackManagerState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
