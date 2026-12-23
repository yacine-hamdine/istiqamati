/// Pure Dart domain models for offline prayer times, location selection,
/// and notification reliability checks.
library;

/// Daily prayer and astronomical markers.
enum PrayerType {
  fajr('fajr', isObligatory: true, arabicName: 'الفجر'),
  sunrise('sunrise', isObligatory: false, arabicName: 'الشروق'),
  dhuhr('dhuhr', isObligatory: true, arabicName: 'الظهر'),
  asr('asr', isObligatory: true, arabicName: 'العصر'),
  maghrib('maghrib', isObligatory: true, arabicName: 'المغرب'),
  isha('isha', isObligatory: true, arabicName: 'العشاء');

  const PrayerType(
    this.key, {
    required this.isObligatory,
    required this.arabicName,
  });

  final String key;
  final bool isObligatory;
  final String arabicName;

  static const List<PrayerType> obligatory = <PrayerType>[
    PrayerType.fajr,
    PrayerType.dhuhr,
    PrayerType.asr,
    PrayerType.maghrib,
    PrayerType.isha,
  ];
}

/// Supported astronomical calculation methods.
enum PrayerCalculationMethodId {
  algeria('algeria', '18° / 17°'),
  mwl('mwl', '18° / 17°'),
  ummAlQura('umm_al_qura', '18.5° / 90m'),
  isna('isna', '15° / 15°'),
  egyptian('egyptian', '19.5° / 17.5°'),
  karachi('karachi', '18° / 18°'),
  dubai('dubai', '18.2° / 18.2°'),
  turkey('turkey', '18° / 17°'),
  custom('custom', 'Custom');

  const PrayerCalculationMethodId(this.dbValue, this.angleLabel);

  final String dbValue;
  final String angleLabel;

  static PrayerCalculationMethodId fromDbValue(String raw) {
    return switch (raw) {
      'algeria' => PrayerCalculationMethodId.algeria,
      'mwl' => PrayerCalculationMethodId.mwl,
      'umm_al_qura' => PrayerCalculationMethodId.ummAlQura,
      'isna' => PrayerCalculationMethodId.isna,
      'egyptian' => PrayerCalculationMethodId.egyptian,
      'karachi' => PrayerCalculationMethodId.karachi,
      'dubai' => PrayerCalculationMethodId.dubai,
      'turkey' => PrayerCalculationMethodId.turkey,
      'custom' => PrayerCalculationMethodId.custom,
      _ => PrayerCalculationMethodId.algeria,
    };
  }
}

/// Juristic school controlling Asr shadow length.
enum PrayerMadhab {
  shafi('shafi'),
  hanafi('hanafi');

  const PrayerMadhab(this.dbValue);

  final String dbValue;

  static PrayerMadhab fromDbValue(String raw) {
    return raw == 'hanafi' ? PrayerMadhab.hanafi : PrayerMadhab.shafi;
  }
}

/// High-latitude twilight adjustment rules.
enum PrayerHighLatitudeRule {
  auto,
  middleOfTheNight,
  seventhOfTheNight,
  twilightAngle,
}

/// Offline city entry loaded from `assets/data/cities_min.json`.
class CityLocation {
  const CityLocation({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.country,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final String nameAr;
  final String country;
  final String countryCode;
  final double latitude;
  final double longitude;

  /// Default fallback location (Algiers, Algeria).
  static const CityLocation algiersDefault = CityLocation(
    id: 'dz-algiers',
    name: 'Algiers',
    nameAr: 'الجزائر',
    country: 'Algeria',
    countryCode: 'DZ',
    latitude: 36.7538,
    longitude: 3.0588,
  );

  String displayName(String languageCode) {
    if (languageCode == 'ar' && nameAr.isNotEmpty) return nameAr;
    return name;
  }

  factory CityLocation.fromJson(Map<String, Object?> json) {
    return CityLocation(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      nameAr: (json['name_ar'] as String?) ?? '',
      country: (json['country'] as String?) ?? '',
      countryCode: (json['country_code'] as String?) ?? '',
      latitude: (json['lat'] as num).toDouble(),
      longitude: (json['lng'] as num).toDouble(),
    );
  }
}

/// Complete calculated prayer schedule for a single calendar day.
class DailyPrayerTimes {
  const DailyPrayerTimes({
    required this.date,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.midnight,
    required this.lastThirdOfNight,
    required this.methodId,
    required this.madhab,
    required this.cityName,
  });

  final DateTime date;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final DateTime midnight;
  final DateTime lastThirdOfNight;
  final PrayerCalculationMethodId methodId;
  final PrayerMadhab madhab;
  final String cityName;

  DateTime timeFor(PrayerType prayer) {
    return switch (prayer) {
      PrayerType.fajr => fajr,
      PrayerType.sunrise => sunrise,
      PrayerType.dhuhr => dhuhr,
      PrayerType.asr => asr,
      PrayerType.maghrib => maghrib,
      PrayerType.isha => isha,
    };
  }
}

/// Live countdown state between the previous and next obligatory prayer.
class NextPrayerSnapshot {
  const NextPrayerSnapshot({
    required this.previousPrayer,
    required this.previousPrayerTime,
    required this.nextPrayer,
    required this.nextPrayerTime,
    required this.remaining,
    required this.elapsedFraction,
    required this.isTomorrowFajr,
  });

  final PrayerType previousPrayer;
  final DateTime previousPrayerTime;
  final PrayerType nextPrayer;
  final DateTime nextPrayerTime;
  final Duration remaining;
  final double elapsedFraction;
  final bool isTomorrowFajr;
}

/// Snapshot of Android/OS notification reliability checks.
class NotificationReliabilityStatus {
  const NotificationReliabilityStatus({
    required this.notificationsEnabled,
    required this.exactAlarmsAllowed,
    required this.batteryOptimizationIgnored,
    required this.isPlatformSupported,
  });

  final bool notificationsEnabled;
  final bool exactAlarmsAllowed;
  final bool batteryOptimizationIgnored;
  final bool isPlatformSupported;

  bool get isFullyReliable =>
      !isPlatformSupported ||
      (notificationsEnabled &&
          exactAlarmsAllowed &&
          batteryOptimizationIgnored);
}
