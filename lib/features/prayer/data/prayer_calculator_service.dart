import 'dart:async';

import 'package:adhan/adhan.dart';

import 'package:istiqamati/features/prayer/domain/prayer_models.dart';

/// 100% offline astronomical prayer times calculator backed by `adhan`.
class PrayerCalculatorService {
  const PrayerCalculatorService();

  /// Computes daily prayer times plus Midnight and Last Third of the Night.
  DailyPrayerTimes calculateForDate({
    required DateTime date,
    required double latitude,
    required double longitude,
    required PrayerCalculationMethodId methodId,
    required PrayerMadhab madhab,
    String cityName = 'Algiers',
    double? customFajrAngle,
    double? customIshaAngle,
    PrayerHighLatitudeRule highLatitudeRule = PrayerHighLatitudeRule.auto,
  }) {
    final coordinates = Coordinates(latitude, longitude);
    final params = _buildParameters(
      coordinates: coordinates,
      methodId: methodId,
      madhab: madhab,
      customFajrAngle: customFajrAngle,
      customIshaAngle: customIshaAngle,
      highLatitudeRule: highLatitudeRule,
    );
    final dateComponents = DateComponents(date.year, date.month, date.day);
    final prayerTimes = PrayerTimes(coordinates, dateComponents, params);
    final sunnahTimes = SunnahTimes(prayerTimes);

    return DailyPrayerTimes(
      date: DateTime(date.year, date.month, date.day),
      fajr: prayerTimes.fajr,
      sunrise: prayerTimes.sunrise,
      dhuhr: prayerTimes.dhuhr,
      asr: prayerTimes.asr,
      maghrib: prayerTimes.maghrib,
      isha: prayerTimes.isha,
      midnight: sunnahTimes.middleOfTheNight,
      lastThirdOfNight: sunnahTimes.lastThirdOfTheNight,
      methodId: methodId,
      madhab: madhab,
      cityName: cityName,
    );
  }

  /// Computes consecutive days of prayer times (used for the 14-day alarm window).
  List<DailyPrayerTimes> calculateRange({
    required DateTime startDate,
    required int days,
    required double latitude,
    required double longitude,
    required PrayerCalculationMethodId methodId,
    required PrayerMadhab madhab,
    String cityName = 'Algiers',
    double? customFajrAngle,
    double? customIshaAngle,
    PrayerHighLatitudeRule highLatitudeRule = PrayerHighLatitudeRule.auto,
  }) {
    final base = DateTime(startDate.year, startDate.month, startDate.day);
    return List<DailyPrayerTimes>.generate(
      days,
      (offset) => calculateForDate(
        date: base.add(Duration(days: offset)),
        latitude: latitude,
        longitude: longitude,
        methodId: methodId,
        madhab: madhab,
        cityName: cityName,
        customFajrAngle: customFajrAngle,
        customIshaAngle: customIshaAngle,
        highLatitudeRule: highLatitudeRule,
      ),
      growable: false,
    );
  }

  /// Determines the active previous/next obligatory prayer window, exact
  /// remaining countdown, and normalized elapsed fraction `[0.0, 1.0]`.
  NextPrayerSnapshot computeNextPrayerSnapshot({
    required DailyPrayerTimes today,
    required DailyPrayerTimes tomorrow,
    DailyPrayerTimes? yesterday,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();

    if (current.isBefore(today.fajr)) {
      final prevTime = yesterday?.isha ?? today.isha.subtract(const Duration(days: 1));
      return _buildSnapshot(
        previousPrayer: PrayerType.isha,
        previousPrayerTime: prevTime,
        nextPrayer: PrayerType.fajr,
        nextPrayerTime: today.fajr,
        now: current,
        isTomorrowFajr: false,
      );
    }

    if (current.isBefore(today.dhuhr)) {
      return _buildSnapshot(
        previousPrayer: PrayerType.fajr,
        previousPrayerTime: today.fajr,
        nextPrayer: PrayerType.dhuhr,
        nextPrayerTime: today.dhuhr,
        now: current,
        isTomorrowFajr: false,
      );
    }

    if (current.isBefore(today.asr)) {
      return _buildSnapshot(
        previousPrayer: PrayerType.dhuhr,
        previousPrayerTime: today.dhuhr,
        nextPrayer: PrayerType.asr,
        nextPrayerTime: today.asr,
        now: current,
        isTomorrowFajr: false,
      );
    }

    if (current.isBefore(today.maghrib)) {
      return _buildSnapshot(
        previousPrayer: PrayerType.asr,
        previousPrayerTime: today.asr,
        nextPrayer: PrayerType.maghrib,
        nextPrayerTime: today.maghrib,
        now: current,
        isTomorrowFajr: false,
      );
    }

    if (current.isBefore(today.isha)) {
      return _buildSnapshot(
        previousPrayer: PrayerType.maghrib,
        previousPrayerTime: today.maghrib,
        nextPrayer: PrayerType.isha,
        nextPrayerTime: today.isha,
        now: current,
        isTomorrowFajr: false,
      );
    }

    return _buildSnapshot(
      previousPrayer: PrayerType.isha,
      previousPrayerTime: today.isha,
      nextPrayer: PrayerType.fajr,
      nextPrayerTime: tomorrow.fajr,
      now: current,
      isTomorrowFajr: true,
    );
  }

  /// Emits a live [NextPrayerSnapshot] immediately and then every second.
  Stream<NextPrayerSnapshot> watchCountdown({
    required double latitude,
    required double longitude,
    required PrayerCalculationMethodId methodId,
    required PrayerMadhab madhab,
    String cityName = 'Algiers',
    double? customFajrAngle,
    double? customIshaAngle,
    PrayerHighLatitudeRule highLatitudeRule = PrayerHighLatitudeRule.auto,
  }) {
    NextPrayerSnapshot computeNow() {
      final now = DateTime.now();
      final yesterday = calculateForDate(
        date: now.subtract(const Duration(days: 1)),
        latitude: latitude,
        longitude: longitude,
        methodId: methodId,
        madhab: madhab,
        cityName: cityName,
        customFajrAngle: customFajrAngle,
        customIshaAngle: customIshaAngle,
        highLatitudeRule: highLatitudeRule,
      );
      final today = calculateForDate(
        date: now,
        latitude: latitude,
        longitude: longitude,
        methodId: methodId,
        madhab: madhab,
        cityName: cityName,
        customFajrAngle: customFajrAngle,
        customIshaAngle: customIshaAngle,
        highLatitudeRule: highLatitudeRule,
      );
      final tomorrow = calculateForDate(
        date: now.add(const Duration(days: 1)),
        latitude: latitude,
        longitude: longitude,
        methodId: methodId,
        madhab: madhab,
        cityName: cityName,
        customFajrAngle: customFajrAngle,
        customIshaAngle: customIshaAngle,
        highLatitudeRule: highLatitudeRule,
      );
      return computeNextPrayerSnapshot(
        today: today,
        tomorrow: tomorrow,
        yesterday: yesterday,
        now: now,
      );
    }

    late final StreamController<NextPrayerSnapshot> controller;
    Timer? timer;

    controller = StreamController<NextPrayerSnapshot>(
      onListen: () {
        controller.add(computeNow());
        timer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (!controller.isClosed) {
            controller.add(computeNow());
          }
        });
      },
      onCancel: () {
        timer?.cancel();
      },
    );

    return controller.stream;
  }

  NextPrayerSnapshot _buildSnapshot({
    required PrayerType previousPrayer,
    required DateTime previousPrayerTime,
    required PrayerType nextPrayer,
    required DateTime nextPrayerTime,
    required DateTime now,
    required bool isTomorrowFajr,
  }) {
    final totalMs = nextPrayerTime
        .difference(previousPrayerTime)
        .inMilliseconds;
    final elapsedMs = now.difference(previousPrayerTime).inMilliseconds;
    final remaining = nextPrayerTime.difference(now);
    final fraction = totalMs > 0
        ? (elapsedMs / totalMs).clamp(0.0, 1.0)
        : 0.0;

    return NextPrayerSnapshot(
      previousPrayer: previousPrayer,
      previousPrayerTime: previousPrayerTime,
      nextPrayer: nextPrayer,
      nextPrayerTime: nextPrayerTime,
      remaining: remaining.isNegative ? Duration.zero : remaining,
      elapsedFraction: fraction,
      isTomorrowFajr: isTomorrowFajr,
    );
  }

  CalculationParameters _buildParameters({
    required Coordinates coordinates,
    required PrayerCalculationMethodId methodId,
    required PrayerMadhab madhab,
    double? customFajrAngle,
    double? customIshaAngle,
    required PrayerHighLatitudeRule highLatitudeRule,
  }) {
    final CalculationParameters params = switch (methodId) {
      // Algeria / Maghreb Ministry of Religious Affairs uses 18° Fajr / 17° Isha.
      PrayerCalculationMethodId.algeria =>
        CalculationMethod.muslim_world_league.getParameters()
          ..fajrAngle = 18.0
          ..ishaAngle = 17.0,
      PrayerCalculationMethodId.mwl =>
        CalculationMethod.muslim_world_league.getParameters(),
      PrayerCalculationMethodId.ummAlQura =>
        CalculationMethod.umm_al_qura.getParameters(),
      PrayerCalculationMethodId.isna =>
        CalculationMethod.north_america.getParameters(),
      PrayerCalculationMethodId.egyptian =>
        CalculationMethod.egyptian.getParameters(),
      PrayerCalculationMethodId.karachi =>
        CalculationMethod.karachi.getParameters(),
      PrayerCalculationMethodId.dubai => CalculationMethod.dubai.getParameters(),
      PrayerCalculationMethodId.turkey =>
        CalculationMethod.turkey.getParameters(),
      PrayerCalculationMethodId.custom => CalculationParameters(
        fajrAngle: customFajrAngle ?? 18.0,
        ishaAngle: customIshaAngle ?? 17.0,
        method: CalculationMethod.other,
      ),
    };

    params.madhab =
        madhab == PrayerMadhab.hanafi ? Madhab.hanafi : Madhab.shafi;

    params.highLatitudeRule = switch (highLatitudeRule) {
      PrayerHighLatitudeRule.auto =>
        coordinates.latitude.abs() >= 48.0
            ? HighLatitudeRule.seventh_of_the_night
            : HighLatitudeRule.middle_of_the_night,
      PrayerHighLatitudeRule.middleOfTheNight =>
        HighLatitudeRule.middle_of_the_night,
      PrayerHighLatitudeRule.seventhOfTheNight =>
        HighLatitudeRule.seventh_of_the_night,
      PrayerHighLatitudeRule.twilightAngle => HighLatitudeRule.twilight_angle,
    };

    return params;
  }
}
