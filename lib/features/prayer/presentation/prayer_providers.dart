import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:istiqamati/features/prayer/data/adhan_notification_service.dart';
import 'package:istiqamati/features/prayer/data/location_service.dart';
import 'package:istiqamati/features/prayer/data/prayer_calculator_service.dart';
import 'package:istiqamati/features/prayer/domain/prayer_models.dart';
import 'package:istiqamati/features/settings/presentation/user_settings_provider.dart';

part 'prayer_providers.g.dart';

@Riverpod(keepAlive: true)
PrayerCalculatorService prayerCalculatorService(Ref ref) {
  return const PrayerCalculatorService();
}

@Riverpod(keepAlive: true)
LocationService locationService(Ref ref) {
  return LocationService();
}

@Riverpod(keepAlive: true)
AdhanNotificationService adhanNotificationService(Ref ref) {
  return AdhanNotificationService(
    calculator: ref.watch(prayerCalculatorServiceProvider),
  );
}

@Riverpod(keepAlive: true)
Future<List<CityLocation>> offlineCities(Ref ref) {
  return ref.watch(locationServiceProvider).loadCities();
}

@riverpod
DailyPrayerTimes todayPrayerTimes(Ref ref) {
  final settings = ref.watch(userSettingsProvider).value;
  final calculator = ref.watch(prayerCalculatorServiceProvider);

  return calculator.calculateForDate(
    date: DateTime.now(),
    latitude: settings?.latitude ?? CityLocation.algiersDefault.latitude,
    longitude: settings?.longitude ?? CityLocation.algiersDefault.longitude,
    methodId: PrayerCalculationMethodId.fromDbValue(
      settings?.calculationMethod ?? 'algeria',
    ),
    madhab: PrayerMadhab.fromDbValue(settings?.madhab ?? 'shafi'),
    cityName: settings?.cityName ?? CityLocation.algiersDefault.name,
    customFajrAngle: settings?.customFajrAngle,
    customIshaAngle: settings?.customIshaAngle,
  );
}

@riverpod
Stream<NextPrayerSnapshot> nextPrayerCountdown(Ref ref) {
  final settings = ref.watch(userSettingsProvider).value;
  final calculator = ref.watch(prayerCalculatorServiceProvider);

  return calculator.watchCountdown(
    latitude: settings?.latitude ?? CityLocation.algiersDefault.latitude,
    longitude: settings?.longitude ?? CityLocation.algiersDefault.longitude,
    methodId: PrayerCalculationMethodId.fromDbValue(
      settings?.calculationMethod ?? 'algeria',
    ),
    madhab: PrayerMadhab.fromDbValue(settings?.madhab ?? 'shafi'),
    cityName: settings?.cityName ?? CityLocation.algiersDefault.name,
    customFajrAngle: settings?.customFajrAngle,
    customIshaAngle: settings?.customIshaAngle,
  );
}

@riverpod
Future<NotificationReliabilityStatus> notificationReliability(Ref ref) {
  return ref.watch(adhanNotificationServiceProvider).checkReliability();
}
