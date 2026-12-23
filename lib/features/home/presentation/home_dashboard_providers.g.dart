// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_dashboard_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Seeds starter daily routines if empty, and streams today's completion state.

@ProviderFor(HomeIstiqamaController)
final homeIstiqamaControllerProvider = HomeIstiqamaControllerProvider._();

/// Seeds starter daily routines if empty, and streams today's completion state.
final class HomeIstiqamaControllerProvider
    extends
        $StreamNotifierProvider<HomeIstiqamaController, HomeIstiqamaSummary> {
  /// Seeds starter daily routines if empty, and streams today's completion state.
  HomeIstiqamaControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeIstiqamaControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeIstiqamaControllerHash();

  @$internal
  @override
  HomeIstiqamaController create() => HomeIstiqamaController();
}

String _$homeIstiqamaControllerHash() =>
    r'6d33ee0b6572a344d59d1c70fe042c7b0f590358';

/// Seeds starter daily routines if empty, and streams today's completion state.

abstract class _$HomeIstiqamaController
    extends $StreamNotifier<HomeIstiqamaSummary> {
  Stream<HomeIstiqamaSummary> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<HomeIstiqamaSummary>, HomeIstiqamaSummary>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<HomeIstiqamaSummary>, HomeIstiqamaSummary>,
              AsyncValue<HomeIstiqamaSummary>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Returns today's curated verse/Hadith reflection.

@ProviderFor(dailyReflection)
final dailyReflectionProvider = DailyReflectionProvider._();

/// Returns today's curated verse/Hadith reflection.

final class DailyReflectionProvider
    extends
        $FunctionalProvider<DailyReflection, DailyReflection, DailyReflection>
    with $Provider<DailyReflection> {
  /// Returns today's curated verse/Hadith reflection.
  DailyReflectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dailyReflectionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dailyReflectionHash();

  @$internal
  @override
  $ProviderElement<DailyReflection> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DailyReflection create(Ref ref) {
    return dailyReflection(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DailyReflection value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DailyReflection>(value),
    );
  }
}

String _$dailyReflectionHash() => r'8dbec880ba926a157276279fb262c3eae60eed92';

/// Watches whether a given reflection reference key is bookmarked.

@ProviderFor(isReflectionBookmarked)
final isReflectionBookmarkedProvider = IsReflectionBookmarkedFamily._();

/// Watches whether a given reflection reference key is bookmarked.

final class IsReflectionBookmarkedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  /// Watches whether a given reflection reference key is bookmarked.
  IsReflectionBookmarkedProvider._({
    required IsReflectionBookmarkedFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'isReflectionBookmarkedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$isReflectionBookmarkedHash();

  @override
  String toString() {
    return r'isReflectionBookmarkedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    final argument = this.argument as String;
    return isReflectionBookmarked(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is IsReflectionBookmarkedProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$isReflectionBookmarkedHash() =>
    r'd596bbc75e5406f617a82736ece8fdeb5b07c8e6';

/// Watches whether a given reflection reference key is bookmarked.

final class IsReflectionBookmarkedFamily extends $Family
    with $FunctionalFamilyOverride<Stream<bool>, String> {
  IsReflectionBookmarkedFamily._()
    : super(
        retry: null,
        name: r'isReflectionBookmarkedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Watches whether a given reflection reference key is bookmarked.

  IsReflectionBookmarkedProvider call(String refKey) =>
      IsReflectionBookmarkedProvider._(argument: refKey, from: this);

  @override
  String toString() => r'isReflectionBookmarkedProvider';
}
