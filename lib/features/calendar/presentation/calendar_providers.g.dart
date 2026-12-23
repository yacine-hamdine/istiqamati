// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(hijriCalendarService)
final hijriCalendarServiceProvider = HijriCalendarServiceProvider._();

final class HijriCalendarServiceProvider
    extends
        $FunctionalProvider<
          HijriCalendarService,
          HijriCalendarService,
          HijriCalendarService
        >
    with $Provider<HijriCalendarService> {
  HijriCalendarServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hijriCalendarServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hijriCalendarServiceHash();

  @$internal
  @override
  $ProviderElement<HijriCalendarService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  HijriCalendarService create(Ref ref) {
    return hijriCalendarService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HijriCalendarService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HijriCalendarService>(value),
    );
  }
}

String _$hijriCalendarServiceHash() =>
    r'8b090e549eb8a72b0649d0b89ec23e74a325a39d';

@ProviderFor(todayHijriDate)
final todayHijriDateProvider = TodayHijriDateProvider._();

final class TodayHijriDateProvider
    extends $FunctionalProvider<HijriDateValue, HijriDateValue, HijriDateValue>
    with $Provider<HijriDateValue> {
  TodayHijriDateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayHijriDateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayHijriDateHash();

  @$internal
  @override
  $ProviderElement<HijriDateValue> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HijriDateValue create(Ref ref) {
    return todayHijriDate(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HijriDateValue value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HijriDateValue>(value),
    );
  }
}

String _$todayHijriDateHash() => r'88522781e97575eff6e8d91813a40a882762e37d';

@ProviderFor(upcomingIslamicEvents)
final upcomingIslamicEventsProvider = UpcomingIslamicEventsProvider._();

final class UpcomingIslamicEventsProvider
    extends
        $FunctionalProvider<
          List<IslamicEventOccurrence>,
          List<IslamicEventOccurrence>,
          List<IslamicEventOccurrence>
        >
    with $Provider<List<IslamicEventOccurrence>> {
  UpcomingIslamicEventsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'upcomingIslamicEventsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$upcomingIslamicEventsHash();

  @$internal
  @override
  $ProviderElement<List<IslamicEventOccurrence>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<IslamicEventOccurrence> create(Ref ref) {
    return upcomingIslamicEvents(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<IslamicEventOccurrence> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<IslamicEventOccurrence>>(value),
    );
  }
}

String _$upcomingIslamicEventsHash() =>
    r'44d12bb4da7428bfea571793f68cff5225c3ee62';
