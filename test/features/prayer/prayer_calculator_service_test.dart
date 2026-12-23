import 'package:flutter_test/flutter_test.dart';

import 'package:istiqamati/features/prayer/data/prayer_calculator_service.dart';
import 'package:istiqamati/features/prayer/domain/prayer_models.dart';

void main() {
  const calculator = PrayerCalculatorService();
  final date = DateTime(2026, 12, 23);

  test('calculates ordered prayer times and Sunnah night markers for Algiers', () {
    final times = calculator.calculateForDate(
      date: date,
      latitude: CityLocation.algiersDefault.latitude,
      longitude: CityLocation.algiersDefault.longitude,
      methodId: PrayerCalculationMethodId.algeria,
      madhab: PrayerMadhab.shafi,
      cityName: 'Algiers',
    );

    expect(times.fajr.isBefore(times.sunrise), isTrue);
    expect(times.sunrise.isBefore(times.dhuhr), isTrue);
    expect(times.dhuhr.isBefore(times.asr), isTrue);
    expect(times.asr.isBefore(times.maghrib), isTrue);
    expect(times.maghrib.isBefore(times.isha), isTrue);
    expect(times.midnight.isAfter(times.maghrib), isTrue);
    expect(times.lastThirdOfNight.isAfter(times.midnight), isTrue);
  });

  test('Hanafi Asr is later than Shafi Asr', () {
    final shafi = calculator.calculateForDate(
      date: date,
      latitude: CityLocation.algiersDefault.latitude,
      longitude: CityLocation.algiersDefault.longitude,
      methodId: PrayerCalculationMethodId.mwl,
      madhab: PrayerMadhab.shafi,
    );
    final hanafi = calculator.calculateForDate(
      date: date,
      latitude: CityLocation.algiersDefault.latitude,
      longitude: CityLocation.algiersDefault.longitude,
      methodId: PrayerCalculationMethodId.mwl,
      madhab: PrayerMadhab.hanafi,
    );

    expect(hanafi.asr.isAfter(shafi.asr), isTrue);
  });

  test('computeNextPrayerSnapshot handles mid-day and post-Isha rollover', () {
    final yesterday = calculator.calculateForDate(
      date: date.subtract(const Duration(days: 1)),
      latitude: 36.7538,
      longitude: 3.0588,
      methodId: PrayerCalculationMethodId.algeria,
      madhab: PrayerMadhab.shafi,
    );
    final today = calculator.calculateForDate(
      date: date,
      latitude: 36.7538,
      longitude: 3.0588,
      methodId: PrayerCalculationMethodId.algeria,
      madhab: PrayerMadhab.shafi,
    );
    final tomorrow = calculator.calculateForDate(
      date: date.add(const Duration(days: 1)),
      latitude: 36.7538,
      longitude: 3.0588,
      methodId: PrayerCalculationMethodId.algeria,
      madhab: PrayerMadhab.shafi,
    );

    final afterAsr = calculator.computeNextPrayerSnapshot(
      today: today,
      tomorrow: tomorrow,
      yesterday: yesterday,
      now: today.asr.add(const Duration(minutes: 30)),
    );
    expect(afterAsr.previousPrayer, PrayerType.asr);
    expect(afterAsr.nextPrayer, PrayerType.maghrib);
    expect(afterAsr.isTomorrowFajr, isFalse);
    expect(afterAsr.elapsedFraction, inInclusiveRange(0.0, 1.0));

    final afterIsha = calculator.computeNextPrayerSnapshot(
      today: today,
      tomorrow: tomorrow,
      yesterday: yesterday,
      now: today.isha.add(const Duration(minutes: 30)),
    );
    expect(afterIsha.previousPrayer, PrayerType.isha);
    expect(afterIsha.nextPrayer, PrayerType.fajr);
    expect(afterIsha.isTomorrowFajr, isTrue);
    expect(afterIsha.nextPrayerTime, tomorrow.fajr);
  });
}
