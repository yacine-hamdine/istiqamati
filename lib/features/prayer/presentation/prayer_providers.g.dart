// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prayer_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(prayerCalculatorService)
final prayerCalculatorServiceProvider = PrayerCalculatorServiceProvider._();

final class PrayerCalculatorServiceProvider
    extends
        $FunctionalProvider<
          PrayerCalculatorService,
          PrayerCalculatorService,
          PrayerCalculatorService
        >
    with $Provider<PrayerCalculatorService> {
  PrayerCalculatorServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'prayerCalculatorServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$prayerCalculatorServiceHash();

  @$internal
  @override
  $ProviderElement<PrayerCalculatorService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PrayerCalculatorService create(Ref ref) {
    return prayerCalculatorService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PrayerCalculatorService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PrayerCalculatorService>(value),
    );
  }
}

String _$prayerCalculatorServiceHash() =>
    r'bbf9d8e588c5accca69de4b2f2c6dd8ff6908fb2';

@ProviderFor(locationService)
final locationServiceProvider = LocationServiceProvider._();

final class LocationServiceProvider
    extends
        $FunctionalProvider<LocationService, LocationService, LocationService>
    with $Provider<LocationService> {
  LocationServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'locationServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$locationServiceHash();

  @$internal
  @override
  $ProviderElement<LocationService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LocationService create(Ref ref) {
    return locationService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocationService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocationService>(value),
    );
  }
}

String _$locationServiceHash() => r'347d171ff0e8ffe39618ec7b7608be7bd7c86f0a';

@ProviderFor(adhanNotificationService)
final adhanNotificationServiceProvider = AdhanNotificationServiceProvider._();

final class AdhanNotificationServiceProvider
    extends
        $FunctionalProvider<
          AdhanNotificationService,
          AdhanNotificationService,
          AdhanNotificationService
        >
    with $Provider<AdhanNotificationService> {
  AdhanNotificationServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adhanNotificationServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adhanNotificationServiceHash();

  @$internal
  @override
  $ProviderElement<AdhanNotificationService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AdhanNotificationService create(Ref ref) {
    return adhanNotificationService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AdhanNotificationService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AdhanNotificationService>(value),
    );
  }
}

String _$adhanNotificationServiceHash() =>
    r'adf5f19df2d68cb6d1fd72ad16c856e0c1364ffe';

@ProviderFor(offlineCities)
final offlineCitiesProvider = OfflineCitiesProvider._();

final class OfflineCitiesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CityLocation>>,
          List<CityLocation>,
          FutureOr<List<CityLocation>>
        >
    with
        $FutureModifier<List<CityLocation>>,
        $FutureProvider<List<CityLocation>> {
  OfflineCitiesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'offlineCitiesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$offlineCitiesHash();

  @$internal
  @override
  $FutureProviderElement<List<CityLocation>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<CityLocation>> create(Ref ref) {
    return offlineCities(ref);
  }
}

String _$offlineCitiesHash() => r'508df3455c87951e028f3d3a053b14d32658a670';

@ProviderFor(todayPrayerTimes)
final todayPrayerTimesProvider = TodayPrayerTimesProvider._();

final class TodayPrayerTimesProvider
    extends
        $FunctionalProvider<
          DailyPrayerTimes,
          DailyPrayerTimes,
          DailyPrayerTimes
        >
    with $Provider<DailyPrayerTimes> {
  TodayPrayerTimesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayPrayerTimesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayPrayerTimesHash();

  @$internal
  @override
  $ProviderElement<DailyPrayerTimes> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DailyPrayerTimes create(Ref ref) {
    return todayPrayerTimes(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DailyPrayerTimes value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DailyPrayerTimes>(value),
    );
  }
}

String _$todayPrayerTimesHash() => r'82c960277244a122f8f59ab6b3f7be737f302979';

@ProviderFor(nextPrayerCountdown)
final nextPrayerCountdownProvider = NextPrayerCountdownProvider._();

final class NextPrayerCountdownProvider
    extends
        $FunctionalProvider<
          AsyncValue<NextPrayerSnapshot>,
          NextPrayerSnapshot,
          Stream<NextPrayerSnapshot>
        >
    with
        $FutureModifier<NextPrayerSnapshot>,
        $StreamProvider<NextPrayerSnapshot> {
  NextPrayerCountdownProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'nextPrayerCountdownProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$nextPrayerCountdownHash();

  @$internal
  @override
  $StreamProviderElement<NextPrayerSnapshot> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<NextPrayerSnapshot> create(Ref ref) {
    return nextPrayerCountdown(ref);
  }
}

String _$nextPrayerCountdownHash() =>
    r'1b10f37aeff474b84eaad6888e40a21db4fa2998';

@ProviderFor(notificationReliability)
final notificationReliabilityProvider = NotificationReliabilityProvider._();

final class NotificationReliabilityProvider
    extends
        $FunctionalProvider<
          AsyncValue<NotificationReliabilityStatus>,
          NotificationReliabilityStatus,
          FutureOr<NotificationReliabilityStatus>
        >
    with
        $FutureModifier<NotificationReliabilityStatus>,
        $FutureProvider<NotificationReliabilityStatus> {
  NotificationReliabilityProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationReliabilityProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationReliabilityHash();

  @$internal
  @override
  $FutureProviderElement<NotificationReliabilityStatus> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<NotificationReliabilityStatus> create(Ref ref) {
    return notificationReliability(ref);
  }
}

String _$notificationReliabilityHash() =>
    r'ac4c3c6f7a51e60494e33e890ffd5bc7f6abf6f2';
