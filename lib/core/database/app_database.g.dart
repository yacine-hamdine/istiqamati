// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UserSettingsTableTable extends UserSettingsTable
    with TableInfo<$UserSettingsTableTable, UserSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _calculationMethodMeta = const VerificationMeta(
    'calculationMethod',
  );
  @override
  late final GeneratedColumn<String> calculationMethod =
      GeneratedColumn<String>(
        'calculation_method',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('algeria'),
      );
  static const VerificationMeta _madhabMeta = const VerificationMeta('madhab');
  @override
  late final GeneratedColumn<String> madhab = GeneratedColumn<String>(
    'madhab',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('shafi'),
  );
  static const VerificationMeta _customFajrAngleMeta = const VerificationMeta(
    'customFajrAngle',
  );
  @override
  late final GeneratedColumn<double> customFajrAngle = GeneratedColumn<double>(
    'custom_fajr_angle',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customIshaAngleMeta = const VerificationMeta(
    'customIshaAngle',
  );
  @override
  late final GeneratedColumn<double> customIshaAngle = GeneratedColumn<double>(
    'custom_isha_angle',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hijriOffsetMeta = const VerificationMeta(
    'hijriOffset',
  );
  @override
  late final GeneratedColumn<int> hijriOffset = GeneratedColumn<int>(
    'hijri_offset',
    aliasedName,
    false,
    check: () => ComparableExpr(hijriOffset).isBetweenValues(-2, 2),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _preferredQuranScriptMeta =
      const VerificationMeta('preferredQuranScript');
  @override
  late final GeneratedColumn<String> preferredQuranScript =
      GeneratedColumn<String>(
        'preferred_quran_script',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('warsh'),
      );
  static const VerificationMeta _translationLangMeta = const VerificationMeta(
    'translationLang',
  );
  @override
  late final GeneratedColumn<String> translationLang = GeneratedColumn<String>(
    'translation_lang',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('en'),
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cityNameMeta = const VerificationMeta(
    'cityName',
  );
  @override
  late final GeneratedColumn<String> cityName = GeneratedColumn<String>(
    'city_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  @override
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('en'),
  );
  static const VerificationMeta _fajrReminderMeta = const VerificationMeta(
    'fajrReminder',
  );
  @override
  late final GeneratedColumn<bool> fajrReminder = GeneratedColumn<bool>(
    'fajr_reminder',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fajr_reminder" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _dhuhrReminderMeta = const VerificationMeta(
    'dhuhrReminder',
  );
  @override
  late final GeneratedColumn<bool> dhuhrReminder = GeneratedColumn<bool>(
    'dhuhr_reminder',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dhuhr_reminder" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _asrReminderMeta = const VerificationMeta(
    'asrReminder',
  );
  @override
  late final GeneratedColumn<bool> asrReminder = GeneratedColumn<bool>(
    'asr_reminder',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("asr_reminder" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _maghribReminderMeta = const VerificationMeta(
    'maghribReminder',
  );
  @override
  late final GeneratedColumn<bool> maghribReminder = GeneratedColumn<bool>(
    'maghrib_reminder',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("maghrib_reminder" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _ishaReminderMeta = const VerificationMeta(
    'ishaReminder',
  );
  @override
  late final GeneratedColumn<bool> ishaReminder = GeneratedColumn<bool>(
    'isha_reminder',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("isha_reminder" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _adhkarMorningReminderMeta =
      const VerificationMeta('adhkarMorningReminder');
  @override
  late final GeneratedColumn<bool> adhkarMorningReminder =
      GeneratedColumn<bool>(
        'adhkar_morning_reminder',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("adhkar_morning_reminder" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _adhkarEveningReminderMeta =
      const VerificationMeta('adhkarEveningReminder');
  @override
  late final GeneratedColumn<bool> adhkarEveningReminder =
      GeneratedColumn<bool>(
        'adhkar_evening_reminder',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("adhkar_evening_reminder" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _fastingReminderMeta = const VerificationMeta(
    'fastingReminder',
  );
  @override
  late final GeneratedColumn<bool> fastingReminder = GeneratedColumn<bool>(
    'fasting_reminder',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fasting_reminder" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    calculationMethod,
    madhab,
    customFajrAngle,
    customIshaAngle,
    hijriOffset,
    preferredQuranScript,
    translationLang,
    latitude,
    longitude,
    cityName,
    themeMode,
    locale,
    fajrReminder,
    dhuhrReminder,
    asrReminder,
    maghribReminder,
    ishaReminder,
    adhkarMorningReminder,
    adhkarEveningReminder,
    fastingReminder,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('calculation_method')) {
      context.handle(
        _calculationMethodMeta,
        calculationMethod.isAcceptableOrUnknown(
          data['calculation_method']!,
          _calculationMethodMeta,
        ),
      );
    }
    if (data.containsKey('madhab')) {
      context.handle(
        _madhabMeta,
        madhab.isAcceptableOrUnknown(data['madhab']!, _madhabMeta),
      );
    }
    if (data.containsKey('custom_fajr_angle')) {
      context.handle(
        _customFajrAngleMeta,
        customFajrAngle.isAcceptableOrUnknown(
          data['custom_fajr_angle']!,
          _customFajrAngleMeta,
        ),
      );
    }
    if (data.containsKey('custom_isha_angle')) {
      context.handle(
        _customIshaAngleMeta,
        customIshaAngle.isAcceptableOrUnknown(
          data['custom_isha_angle']!,
          _customIshaAngleMeta,
        ),
      );
    }
    if (data.containsKey('hijri_offset')) {
      context.handle(
        _hijriOffsetMeta,
        hijriOffset.isAcceptableOrUnknown(
          data['hijri_offset']!,
          _hijriOffsetMeta,
        ),
      );
    }
    if (data.containsKey('preferred_quran_script')) {
      context.handle(
        _preferredQuranScriptMeta,
        preferredQuranScript.isAcceptableOrUnknown(
          data['preferred_quran_script']!,
          _preferredQuranScriptMeta,
        ),
      );
    }
    if (data.containsKey('translation_lang')) {
      context.handle(
        _translationLangMeta,
        translationLang.isAcceptableOrUnknown(
          data['translation_lang']!,
          _translationLangMeta,
        ),
      );
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('city_name')) {
      context.handle(
        _cityNameMeta,
        cityName.isAcceptableOrUnknown(data['city_name']!, _cityNameMeta),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('locale')) {
      context.handle(
        _localeMeta,
        locale.isAcceptableOrUnknown(data['locale']!, _localeMeta),
      );
    }
    if (data.containsKey('fajr_reminder')) {
      context.handle(
        _fajrReminderMeta,
        fajrReminder.isAcceptableOrUnknown(
          data['fajr_reminder']!,
          _fajrReminderMeta,
        ),
      );
    }
    if (data.containsKey('dhuhr_reminder')) {
      context.handle(
        _dhuhrReminderMeta,
        dhuhrReminder.isAcceptableOrUnknown(
          data['dhuhr_reminder']!,
          _dhuhrReminderMeta,
        ),
      );
    }
    if (data.containsKey('asr_reminder')) {
      context.handle(
        _asrReminderMeta,
        asrReminder.isAcceptableOrUnknown(
          data['asr_reminder']!,
          _asrReminderMeta,
        ),
      );
    }
    if (data.containsKey('maghrib_reminder')) {
      context.handle(
        _maghribReminderMeta,
        maghribReminder.isAcceptableOrUnknown(
          data['maghrib_reminder']!,
          _maghribReminderMeta,
        ),
      );
    }
    if (data.containsKey('isha_reminder')) {
      context.handle(
        _ishaReminderMeta,
        ishaReminder.isAcceptableOrUnknown(
          data['isha_reminder']!,
          _ishaReminderMeta,
        ),
      );
    }
    if (data.containsKey('adhkar_morning_reminder')) {
      context.handle(
        _adhkarMorningReminderMeta,
        adhkarMorningReminder.isAcceptableOrUnknown(
          data['adhkar_morning_reminder']!,
          _adhkarMorningReminderMeta,
        ),
      );
    }
    if (data.containsKey('adhkar_evening_reminder')) {
      context.handle(
        _adhkarEveningReminderMeta,
        adhkarEveningReminder.isAcceptableOrUnknown(
          data['adhkar_evening_reminder']!,
          _adhkarEveningReminderMeta,
        ),
      );
    }
    if (data.containsKey('fasting_reminder')) {
      context.handle(
        _fastingReminderMeta,
        fastingReminder.isAcceptableOrUnknown(
          data['fasting_reminder']!,
          _fastingReminderMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      calculationMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calculation_method'],
      )!,
      madhab: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}madhab'],
      )!,
      customFajrAngle: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}custom_fajr_angle'],
      ),
      customIshaAngle: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}custom_isha_angle'],
      ),
      hijriOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hijri_offset'],
      )!,
      preferredQuranScript: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_quran_script'],
      )!,
      translationLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation_lang'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      cityName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city_name'],
      ),
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      )!,
      fajrReminder: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fajr_reminder'],
      )!,
      dhuhrReminder: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dhuhr_reminder'],
      )!,
      asrReminder: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}asr_reminder'],
      )!,
      maghribReminder: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}maghrib_reminder'],
      )!,
      ishaReminder: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isha_reminder'],
      )!,
      adhkarMorningReminder: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}adhkar_morning_reminder'],
      )!,
      adhkarEveningReminder: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}adhkar_evening_reminder'],
      )!,
      fastingReminder: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fasting_reminder'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserSettingsTableTable createAlias(String alias) {
    return $UserSettingsTableTable(attachedDatabase, alias);
  }
}

class UserSettingsRow extends DataClass implements Insertable<UserSettingsRow> {
  final int id;

  /// e.g. `algeria`, `mwl`, `umm_al_qura`, `egypt`, `karachi`, `custom`
  final String calculationMethod;

  /// `shafi` | `hanafi`
  final String madhab;
  final double? customFajrAngle;
  final double? customIshaAngle;

  /// Moon-sighting offset constrained between -2 and +2 days.
  final int hijriOffset;

  /// `warsh` | `hafs`
  final String preferredQuranScript;

  /// `fr` | `en` | `none`
  final String translationLang;
  final double? latitude;
  final double? longitude;
  final String? cityName;

  /// `system` | `light` | `dark`
  final String themeMode;

  /// `ar` | `fr` | `en`
  final String locale;
  final bool fajrReminder;
  final bool dhuhrReminder;
  final bool asrReminder;
  final bool maghribReminder;
  final bool ishaReminder;
  final bool adhkarMorningReminder;
  final bool adhkarEveningReminder;
  final bool fastingReminder;
  final DateTime updatedAt;
  const UserSettingsRow({
    required this.id,
    required this.calculationMethod,
    required this.madhab,
    this.customFajrAngle,
    this.customIshaAngle,
    required this.hijriOffset,
    required this.preferredQuranScript,
    required this.translationLang,
    this.latitude,
    this.longitude,
    this.cityName,
    required this.themeMode,
    required this.locale,
    required this.fajrReminder,
    required this.dhuhrReminder,
    required this.asrReminder,
    required this.maghribReminder,
    required this.ishaReminder,
    required this.adhkarMorningReminder,
    required this.adhkarEveningReminder,
    required this.fastingReminder,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['calculation_method'] = Variable<String>(calculationMethod);
    map['madhab'] = Variable<String>(madhab);
    if (!nullToAbsent || customFajrAngle != null) {
      map['custom_fajr_angle'] = Variable<double>(customFajrAngle);
    }
    if (!nullToAbsent || customIshaAngle != null) {
      map['custom_isha_angle'] = Variable<double>(customIshaAngle);
    }
    map['hijri_offset'] = Variable<int>(hijriOffset);
    map['preferred_quran_script'] = Variable<String>(preferredQuranScript);
    map['translation_lang'] = Variable<String>(translationLang);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || cityName != null) {
      map['city_name'] = Variable<String>(cityName);
    }
    map['theme_mode'] = Variable<String>(themeMode);
    map['locale'] = Variable<String>(locale);
    map['fajr_reminder'] = Variable<bool>(fajrReminder);
    map['dhuhr_reminder'] = Variable<bool>(dhuhrReminder);
    map['asr_reminder'] = Variable<bool>(asrReminder);
    map['maghrib_reminder'] = Variable<bool>(maghribReminder);
    map['isha_reminder'] = Variable<bool>(ishaReminder);
    map['adhkar_morning_reminder'] = Variable<bool>(adhkarMorningReminder);
    map['adhkar_evening_reminder'] = Variable<bool>(adhkarEveningReminder);
    map['fasting_reminder'] = Variable<bool>(fastingReminder);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return UserSettingsTableCompanion(
      id: Value(id),
      calculationMethod: Value(calculationMethod),
      madhab: Value(madhab),
      customFajrAngle: customFajrAngle == null && nullToAbsent
          ? const Value.absent()
          : Value(customFajrAngle),
      customIshaAngle: customIshaAngle == null && nullToAbsent
          ? const Value.absent()
          : Value(customIshaAngle),
      hijriOffset: Value(hijriOffset),
      preferredQuranScript: Value(preferredQuranScript),
      translationLang: Value(translationLang),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      cityName: cityName == null && nullToAbsent
          ? const Value.absent()
          : Value(cityName),
      themeMode: Value(themeMode),
      locale: Value(locale),
      fajrReminder: Value(fajrReminder),
      dhuhrReminder: Value(dhuhrReminder),
      asrReminder: Value(asrReminder),
      maghribReminder: Value(maghribReminder),
      ishaReminder: Value(ishaReminder),
      adhkarMorningReminder: Value(adhkarMorningReminder),
      adhkarEveningReminder: Value(adhkarEveningReminder),
      fastingReminder: Value(fastingReminder),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      calculationMethod: serializer.fromJson<String>(json['calculationMethod']),
      madhab: serializer.fromJson<String>(json['madhab']),
      customFajrAngle: serializer.fromJson<double?>(json['customFajrAngle']),
      customIshaAngle: serializer.fromJson<double?>(json['customIshaAngle']),
      hijriOffset: serializer.fromJson<int>(json['hijriOffset']),
      preferredQuranScript: serializer.fromJson<String>(
        json['preferredQuranScript'],
      ),
      translationLang: serializer.fromJson<String>(json['translationLang']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      cityName: serializer.fromJson<String?>(json['cityName']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      locale: serializer.fromJson<String>(json['locale']),
      fajrReminder: serializer.fromJson<bool>(json['fajrReminder']),
      dhuhrReminder: serializer.fromJson<bool>(json['dhuhrReminder']),
      asrReminder: serializer.fromJson<bool>(json['asrReminder']),
      maghribReminder: serializer.fromJson<bool>(json['maghribReminder']),
      ishaReminder: serializer.fromJson<bool>(json['ishaReminder']),
      adhkarMorningReminder: serializer.fromJson<bool>(
        json['adhkarMorningReminder'],
      ),
      adhkarEveningReminder: serializer.fromJson<bool>(
        json['adhkarEveningReminder'],
      ),
      fastingReminder: serializer.fromJson<bool>(json['fastingReminder']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'calculationMethod': serializer.toJson<String>(calculationMethod),
      'madhab': serializer.toJson<String>(madhab),
      'customFajrAngle': serializer.toJson<double?>(customFajrAngle),
      'customIshaAngle': serializer.toJson<double?>(customIshaAngle),
      'hijriOffset': serializer.toJson<int>(hijriOffset),
      'preferredQuranScript': serializer.toJson<String>(preferredQuranScript),
      'translationLang': serializer.toJson<String>(translationLang),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'cityName': serializer.toJson<String?>(cityName),
      'themeMode': serializer.toJson<String>(themeMode),
      'locale': serializer.toJson<String>(locale),
      'fajrReminder': serializer.toJson<bool>(fajrReminder),
      'dhuhrReminder': serializer.toJson<bool>(dhuhrReminder),
      'asrReminder': serializer.toJson<bool>(asrReminder),
      'maghribReminder': serializer.toJson<bool>(maghribReminder),
      'ishaReminder': serializer.toJson<bool>(ishaReminder),
      'adhkarMorningReminder': serializer.toJson<bool>(adhkarMorningReminder),
      'adhkarEveningReminder': serializer.toJson<bool>(adhkarEveningReminder),
      'fastingReminder': serializer.toJson<bool>(fastingReminder),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserSettingsRow copyWith({
    int? id,
    String? calculationMethod,
    String? madhab,
    Value<double?> customFajrAngle = const Value.absent(),
    Value<double?> customIshaAngle = const Value.absent(),
    int? hijriOffset,
    String? preferredQuranScript,
    String? translationLang,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<String?> cityName = const Value.absent(),
    String? themeMode,
    String? locale,
    bool? fajrReminder,
    bool? dhuhrReminder,
    bool? asrReminder,
    bool? maghribReminder,
    bool? ishaReminder,
    bool? adhkarMorningReminder,
    bool? adhkarEveningReminder,
    bool? fastingReminder,
    DateTime? updatedAt,
  }) => UserSettingsRow(
    id: id ?? this.id,
    calculationMethod: calculationMethod ?? this.calculationMethod,
    madhab: madhab ?? this.madhab,
    customFajrAngle: customFajrAngle.present
        ? customFajrAngle.value
        : this.customFajrAngle,
    customIshaAngle: customIshaAngle.present
        ? customIshaAngle.value
        : this.customIshaAngle,
    hijriOffset: hijriOffset ?? this.hijriOffset,
    preferredQuranScript: preferredQuranScript ?? this.preferredQuranScript,
    translationLang: translationLang ?? this.translationLang,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    cityName: cityName.present ? cityName.value : this.cityName,
    themeMode: themeMode ?? this.themeMode,
    locale: locale ?? this.locale,
    fajrReminder: fajrReminder ?? this.fajrReminder,
    dhuhrReminder: dhuhrReminder ?? this.dhuhrReminder,
    asrReminder: asrReminder ?? this.asrReminder,
    maghribReminder: maghribReminder ?? this.maghribReminder,
    ishaReminder: ishaReminder ?? this.ishaReminder,
    adhkarMorningReminder: adhkarMorningReminder ?? this.adhkarMorningReminder,
    adhkarEveningReminder: adhkarEveningReminder ?? this.adhkarEveningReminder,
    fastingReminder: fastingReminder ?? this.fastingReminder,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserSettingsRow copyWithCompanion(UserSettingsTableCompanion data) {
    return UserSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      calculationMethod: data.calculationMethod.present
          ? data.calculationMethod.value
          : this.calculationMethod,
      madhab: data.madhab.present ? data.madhab.value : this.madhab,
      customFajrAngle: data.customFajrAngle.present
          ? data.customFajrAngle.value
          : this.customFajrAngle,
      customIshaAngle: data.customIshaAngle.present
          ? data.customIshaAngle.value
          : this.customIshaAngle,
      hijriOffset: data.hijriOffset.present
          ? data.hijriOffset.value
          : this.hijriOffset,
      preferredQuranScript: data.preferredQuranScript.present
          ? data.preferredQuranScript.value
          : this.preferredQuranScript,
      translationLang: data.translationLang.present
          ? data.translationLang.value
          : this.translationLang,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      cityName: data.cityName.present ? data.cityName.value : this.cityName,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      locale: data.locale.present ? data.locale.value : this.locale,
      fajrReminder: data.fajrReminder.present
          ? data.fajrReminder.value
          : this.fajrReminder,
      dhuhrReminder: data.dhuhrReminder.present
          ? data.dhuhrReminder.value
          : this.dhuhrReminder,
      asrReminder: data.asrReminder.present
          ? data.asrReminder.value
          : this.asrReminder,
      maghribReminder: data.maghribReminder.present
          ? data.maghribReminder.value
          : this.maghribReminder,
      ishaReminder: data.ishaReminder.present
          ? data.ishaReminder.value
          : this.ishaReminder,
      adhkarMorningReminder: data.adhkarMorningReminder.present
          ? data.adhkarMorningReminder.value
          : this.adhkarMorningReminder,
      adhkarEveningReminder: data.adhkarEveningReminder.present
          ? data.adhkarEveningReminder.value
          : this.adhkarEveningReminder,
      fastingReminder: data.fastingReminder.present
          ? data.fastingReminder.value
          : this.fastingReminder,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsRow(')
          ..write('id: $id, ')
          ..write('calculationMethod: $calculationMethod, ')
          ..write('madhab: $madhab, ')
          ..write('customFajrAngle: $customFajrAngle, ')
          ..write('customIshaAngle: $customIshaAngle, ')
          ..write('hijriOffset: $hijriOffset, ')
          ..write('preferredQuranScript: $preferredQuranScript, ')
          ..write('translationLang: $translationLang, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('cityName: $cityName, ')
          ..write('themeMode: $themeMode, ')
          ..write('locale: $locale, ')
          ..write('fajrReminder: $fajrReminder, ')
          ..write('dhuhrReminder: $dhuhrReminder, ')
          ..write('asrReminder: $asrReminder, ')
          ..write('maghribReminder: $maghribReminder, ')
          ..write('ishaReminder: $ishaReminder, ')
          ..write('adhkarMorningReminder: $adhkarMorningReminder, ')
          ..write('adhkarEveningReminder: $adhkarEveningReminder, ')
          ..write('fastingReminder: $fastingReminder, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    calculationMethod,
    madhab,
    customFajrAngle,
    customIshaAngle,
    hijriOffset,
    preferredQuranScript,
    translationLang,
    latitude,
    longitude,
    cityName,
    themeMode,
    locale,
    fajrReminder,
    dhuhrReminder,
    asrReminder,
    maghribReminder,
    ishaReminder,
    adhkarMorningReminder,
    adhkarEveningReminder,
    fastingReminder,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserSettingsRow &&
          other.id == this.id &&
          other.calculationMethod == this.calculationMethod &&
          other.madhab == this.madhab &&
          other.customFajrAngle == this.customFajrAngle &&
          other.customIshaAngle == this.customIshaAngle &&
          other.hijriOffset == this.hijriOffset &&
          other.preferredQuranScript == this.preferredQuranScript &&
          other.translationLang == this.translationLang &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.cityName == this.cityName &&
          other.themeMode == this.themeMode &&
          other.locale == this.locale &&
          other.fajrReminder == this.fajrReminder &&
          other.dhuhrReminder == this.dhuhrReminder &&
          other.asrReminder == this.asrReminder &&
          other.maghribReminder == this.maghribReminder &&
          other.ishaReminder == this.ishaReminder &&
          other.adhkarMorningReminder == this.adhkarMorningReminder &&
          other.adhkarEveningReminder == this.adhkarEveningReminder &&
          other.fastingReminder == this.fastingReminder &&
          other.updatedAt == this.updatedAt);
}

class UserSettingsTableCompanion extends UpdateCompanion<UserSettingsRow> {
  final Value<int> id;
  final Value<String> calculationMethod;
  final Value<String> madhab;
  final Value<double?> customFajrAngle;
  final Value<double?> customIshaAngle;
  final Value<int> hijriOffset;
  final Value<String> preferredQuranScript;
  final Value<String> translationLang;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<String?> cityName;
  final Value<String> themeMode;
  final Value<String> locale;
  final Value<bool> fajrReminder;
  final Value<bool> dhuhrReminder;
  final Value<bool> asrReminder;
  final Value<bool> maghribReminder;
  final Value<bool> ishaReminder;
  final Value<bool> adhkarMorningReminder;
  final Value<bool> adhkarEveningReminder;
  final Value<bool> fastingReminder;
  final Value<DateTime> updatedAt;
  const UserSettingsTableCompanion({
    this.id = const Value.absent(),
    this.calculationMethod = const Value.absent(),
    this.madhab = const Value.absent(),
    this.customFajrAngle = const Value.absent(),
    this.customIshaAngle = const Value.absent(),
    this.hijriOffset = const Value.absent(),
    this.preferredQuranScript = const Value.absent(),
    this.translationLang = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.cityName = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.locale = const Value.absent(),
    this.fajrReminder = const Value.absent(),
    this.dhuhrReminder = const Value.absent(),
    this.asrReminder = const Value.absent(),
    this.maghribReminder = const Value.absent(),
    this.ishaReminder = const Value.absent(),
    this.adhkarMorningReminder = const Value.absent(),
    this.adhkarEveningReminder = const Value.absent(),
    this.fastingReminder = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  UserSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    this.calculationMethod = const Value.absent(),
    this.madhab = const Value.absent(),
    this.customFajrAngle = const Value.absent(),
    this.customIshaAngle = const Value.absent(),
    this.hijriOffset = const Value.absent(),
    this.preferredQuranScript = const Value.absent(),
    this.translationLang = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.cityName = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.locale = const Value.absent(),
    this.fajrReminder = const Value.absent(),
    this.dhuhrReminder = const Value.absent(),
    this.asrReminder = const Value.absent(),
    this.maghribReminder = const Value.absent(),
    this.ishaReminder = const Value.absent(),
    this.adhkarMorningReminder = const Value.absent(),
    this.adhkarEveningReminder = const Value.absent(),
    this.fastingReminder = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  static Insertable<UserSettingsRow> custom({
    Expression<int>? id,
    Expression<String>? calculationMethod,
    Expression<String>? madhab,
    Expression<double>? customFajrAngle,
    Expression<double>? customIshaAngle,
    Expression<int>? hijriOffset,
    Expression<String>? preferredQuranScript,
    Expression<String>? translationLang,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? cityName,
    Expression<String>? themeMode,
    Expression<String>? locale,
    Expression<bool>? fajrReminder,
    Expression<bool>? dhuhrReminder,
    Expression<bool>? asrReminder,
    Expression<bool>? maghribReminder,
    Expression<bool>? ishaReminder,
    Expression<bool>? adhkarMorningReminder,
    Expression<bool>? adhkarEveningReminder,
    Expression<bool>? fastingReminder,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (calculationMethod != null) 'calculation_method': calculationMethod,
      if (madhab != null) 'madhab': madhab,
      if (customFajrAngle != null) 'custom_fajr_angle': customFajrAngle,
      if (customIshaAngle != null) 'custom_isha_angle': customIshaAngle,
      if (hijriOffset != null) 'hijri_offset': hijriOffset,
      if (preferredQuranScript != null)
        'preferred_quran_script': preferredQuranScript,
      if (translationLang != null) 'translation_lang': translationLang,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (cityName != null) 'city_name': cityName,
      if (themeMode != null) 'theme_mode': themeMode,
      if (locale != null) 'locale': locale,
      if (fajrReminder != null) 'fajr_reminder': fajrReminder,
      if (dhuhrReminder != null) 'dhuhr_reminder': dhuhrReminder,
      if (asrReminder != null) 'asr_reminder': asrReminder,
      if (maghribReminder != null) 'maghrib_reminder': maghribReminder,
      if (ishaReminder != null) 'isha_reminder': ishaReminder,
      if (adhkarMorningReminder != null)
        'adhkar_morning_reminder': adhkarMorningReminder,
      if (adhkarEveningReminder != null)
        'adhkar_evening_reminder': adhkarEveningReminder,
      if (fastingReminder != null) 'fasting_reminder': fastingReminder,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  UserSettingsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? calculationMethod,
    Value<String>? madhab,
    Value<double?>? customFajrAngle,
    Value<double?>? customIshaAngle,
    Value<int>? hijriOffset,
    Value<String>? preferredQuranScript,
    Value<String>? translationLang,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<String?>? cityName,
    Value<String>? themeMode,
    Value<String>? locale,
    Value<bool>? fajrReminder,
    Value<bool>? dhuhrReminder,
    Value<bool>? asrReminder,
    Value<bool>? maghribReminder,
    Value<bool>? ishaReminder,
    Value<bool>? adhkarMorningReminder,
    Value<bool>? adhkarEveningReminder,
    Value<bool>? fastingReminder,
    Value<DateTime>? updatedAt,
  }) {
    return UserSettingsTableCompanion(
      id: id ?? this.id,
      calculationMethod: calculationMethod ?? this.calculationMethod,
      madhab: madhab ?? this.madhab,
      customFajrAngle: customFajrAngle ?? this.customFajrAngle,
      customIshaAngle: customIshaAngle ?? this.customIshaAngle,
      hijriOffset: hijriOffset ?? this.hijriOffset,
      preferredQuranScript: preferredQuranScript ?? this.preferredQuranScript,
      translationLang: translationLang ?? this.translationLang,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      cityName: cityName ?? this.cityName,
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      fajrReminder: fajrReminder ?? this.fajrReminder,
      dhuhrReminder: dhuhrReminder ?? this.dhuhrReminder,
      asrReminder: asrReminder ?? this.asrReminder,
      maghribReminder: maghribReminder ?? this.maghribReminder,
      ishaReminder: ishaReminder ?? this.ishaReminder,
      adhkarMorningReminder:
          adhkarMorningReminder ?? this.adhkarMorningReminder,
      adhkarEveningReminder:
          adhkarEveningReminder ?? this.adhkarEveningReminder,
      fastingReminder: fastingReminder ?? this.fastingReminder,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (calculationMethod.present) {
      map['calculation_method'] = Variable<String>(calculationMethod.value);
    }
    if (madhab.present) {
      map['madhab'] = Variable<String>(madhab.value);
    }
    if (customFajrAngle.present) {
      map['custom_fajr_angle'] = Variable<double>(customFajrAngle.value);
    }
    if (customIshaAngle.present) {
      map['custom_isha_angle'] = Variable<double>(customIshaAngle.value);
    }
    if (hijriOffset.present) {
      map['hijri_offset'] = Variable<int>(hijriOffset.value);
    }
    if (preferredQuranScript.present) {
      map['preferred_quran_script'] = Variable<String>(
        preferredQuranScript.value,
      );
    }
    if (translationLang.present) {
      map['translation_lang'] = Variable<String>(translationLang.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (cityName.present) {
      map['city_name'] = Variable<String>(cityName.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (fajrReminder.present) {
      map['fajr_reminder'] = Variable<bool>(fajrReminder.value);
    }
    if (dhuhrReminder.present) {
      map['dhuhr_reminder'] = Variable<bool>(dhuhrReminder.value);
    }
    if (asrReminder.present) {
      map['asr_reminder'] = Variable<bool>(asrReminder.value);
    }
    if (maghribReminder.present) {
      map['maghrib_reminder'] = Variable<bool>(maghribReminder.value);
    }
    if (ishaReminder.present) {
      map['isha_reminder'] = Variable<bool>(ishaReminder.value);
    }
    if (adhkarMorningReminder.present) {
      map['adhkar_morning_reminder'] = Variable<bool>(
        adhkarMorningReminder.value,
      );
    }
    if (adhkarEveningReminder.present) {
      map['adhkar_evening_reminder'] = Variable<bool>(
        adhkarEveningReminder.value,
      );
    }
    if (fastingReminder.present) {
      map['fasting_reminder'] = Variable<bool>(fastingReminder.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('calculationMethod: $calculationMethod, ')
          ..write('madhab: $madhab, ')
          ..write('customFajrAngle: $customFajrAngle, ')
          ..write('customIshaAngle: $customIshaAngle, ')
          ..write('hijriOffset: $hijriOffset, ')
          ..write('preferredQuranScript: $preferredQuranScript, ')
          ..write('translationLang: $translationLang, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('cityName: $cityName, ')
          ..write('themeMode: $themeMode, ')
          ..write('locale: $locale, ')
          ..write('fajrReminder: $fajrReminder, ')
          ..write('dhuhrReminder: $dhuhrReminder, ')
          ..write('asrReminder: $asrReminder, ')
          ..write('maghribReminder: $maghribReminder, ')
          ..write('ishaReminder: $ishaReminder, ')
          ..write('adhkarMorningReminder: $adhkarMorningReminder, ')
          ..write('adhkarEveningReminder: $adhkarEveningReminder, ')
          ..write('fastingReminder: $fastingReminder, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $RoutineDefinitionsTableTable extends RoutineDefinitionsTable
    with TableInfo<$RoutineDefinitionsTableTable, RoutineDefinitionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineDefinitionsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduleTypeMeta = const VerificationMeta(
    'scheduleType',
  );
  @override
  late final GeneratedColumn<String> scheduleType = GeneratedColumn<String>(
    'schedule_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('daily'),
  );
  static const VerificationMeta _targetCountMeta = const VerificationMeta(
    'targetCount',
  );
  @override
  late final GeneratedColumn<int> targetCount = GeneratedColumn<int>(
    'target_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    key,
    title,
    category,
    scheduleType,
    targetCount,
    isArchived,
    sortOrder,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_definitions';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineDefinitionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('schedule_type')) {
      context.handle(
        _scheduleTypeMeta,
        scheduleType.isAcceptableOrUnknown(
          data['schedule_type']!,
          _scheduleTypeMeta,
        ),
      );
    }
    if (data.containsKey('target_count')) {
      context.handle(
        _targetCountMeta,
        targetCount.isAcceptableOrUnknown(
          data['target_count']!,
          _targetCountMeta,
        ),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineDefinitionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineDefinitionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      scheduleType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_type'],
      )!,
      targetCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_count'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RoutineDefinitionsTableTable createAlias(String alias) {
    return $RoutineDefinitionsTableTable(attachedDatabase, alias);
  }
}

class RoutineDefinitionRow extends DataClass
    implements Insertable<RoutineDefinitionRow> {
  final int id;

  /// Optional stable key for built-in routines (null for user-created items).
  final String? key;
  final String title;

  /// `prayer` | `fasting` | `dhikr` | `charity` | `custom`
  final String category;

  /// `daily` | `weekly` | `hijri_white_days` | `mon_thu`
  final String scheduleType;
  final int targetCount;
  final bool isArchived;
  final int sortOrder;
  final DateTime createdAt;
  const RoutineDefinitionRow({
    required this.id,
    this.key,
    required this.title,
    required this.category,
    required this.scheduleType,
    required this.targetCount,
    required this.isArchived,
    required this.sortOrder,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || key != null) {
      map['key'] = Variable<String>(key);
    }
    map['title'] = Variable<String>(title);
    map['category'] = Variable<String>(category);
    map['schedule_type'] = Variable<String>(scheduleType);
    map['target_count'] = Variable<int>(targetCount);
    map['is_archived'] = Variable<bool>(isArchived);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RoutineDefinitionsTableCompanion toCompanion(bool nullToAbsent) {
    return RoutineDefinitionsTableCompanion(
      id: Value(id),
      key: key == null && nullToAbsent ? const Value.absent() : Value(key),
      title: Value(title),
      category: Value(category),
      scheduleType: Value(scheduleType),
      targetCount: Value(targetCount),
      isArchived: Value(isArchived),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
    );
  }

  factory RoutineDefinitionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineDefinitionRow(
      id: serializer.fromJson<int>(json['id']),
      key: serializer.fromJson<String?>(json['key']),
      title: serializer.fromJson<String>(json['title']),
      category: serializer.fromJson<String>(json['category']),
      scheduleType: serializer.fromJson<String>(json['scheduleType']),
      targetCount: serializer.fromJson<int>(json['targetCount']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'key': serializer.toJson<String?>(key),
      'title': serializer.toJson<String>(title),
      'category': serializer.toJson<String>(category),
      'scheduleType': serializer.toJson<String>(scheduleType),
      'targetCount': serializer.toJson<int>(targetCount),
      'isArchived': serializer.toJson<bool>(isArchived),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  RoutineDefinitionRow copyWith({
    int? id,
    Value<String?> key = const Value.absent(),
    String? title,
    String? category,
    String? scheduleType,
    int? targetCount,
    bool? isArchived,
    int? sortOrder,
    DateTime? createdAt,
  }) => RoutineDefinitionRow(
    id: id ?? this.id,
    key: key.present ? key.value : this.key,
    title: title ?? this.title,
    category: category ?? this.category,
    scheduleType: scheduleType ?? this.scheduleType,
    targetCount: targetCount ?? this.targetCount,
    isArchived: isArchived ?? this.isArchived,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
  );
  RoutineDefinitionRow copyWithCompanion(
    RoutineDefinitionsTableCompanion data,
  ) {
    return RoutineDefinitionRow(
      id: data.id.present ? data.id.value : this.id,
      key: data.key.present ? data.key.value : this.key,
      title: data.title.present ? data.title.value : this.title,
      category: data.category.present ? data.category.value : this.category,
      scheduleType: data.scheduleType.present
          ? data.scheduleType.value
          : this.scheduleType,
      targetCount: data.targetCount.present
          ? data.targetCount.value
          : this.targetCount,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineDefinitionRow(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('scheduleType: $scheduleType, ')
          ..write('targetCount: $targetCount, ')
          ..write('isArchived: $isArchived, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    key,
    title,
    category,
    scheduleType,
    targetCount,
    isArchived,
    sortOrder,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineDefinitionRow &&
          other.id == this.id &&
          other.key == this.key &&
          other.title == this.title &&
          other.category == this.category &&
          other.scheduleType == this.scheduleType &&
          other.targetCount == this.targetCount &&
          other.isArchived == this.isArchived &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt);
}

class RoutineDefinitionsTableCompanion
    extends UpdateCompanion<RoutineDefinitionRow> {
  final Value<int> id;
  final Value<String?> key;
  final Value<String> title;
  final Value<String> category;
  final Value<String> scheduleType;
  final Value<int> targetCount;
  final Value<bool> isArchived;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  const RoutineDefinitionsTableCompanion({
    this.id = const Value.absent(),
    this.key = const Value.absent(),
    this.title = const Value.absent(),
    this.category = const Value.absent(),
    this.scheduleType = const Value.absent(),
    this.targetCount = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  RoutineDefinitionsTableCompanion.insert({
    this.id = const Value.absent(),
    this.key = const Value.absent(),
    required String title,
    required String category,
    this.scheduleType = const Value.absent(),
    this.targetCount = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : title = Value(title),
       category = Value(category);
  static Insertable<RoutineDefinitionRow> custom({
    Expression<int>? id,
    Expression<String>? key,
    Expression<String>? title,
    Expression<String>? category,
    Expression<String>? scheduleType,
    Expression<int>? targetCount,
    Expression<bool>? isArchived,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (key != null) 'key': key,
      if (title != null) 'title': title,
      if (category != null) 'category': category,
      if (scheduleType != null) 'schedule_type': scheduleType,
      if (targetCount != null) 'target_count': targetCount,
      if (isArchived != null) 'is_archived': isArchived,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  RoutineDefinitionsTableCompanion copyWith({
    Value<int>? id,
    Value<String?>? key,
    Value<String>? title,
    Value<String>? category,
    Value<String>? scheduleType,
    Value<int>? targetCount,
    Value<bool>? isArchived,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
  }) {
    return RoutineDefinitionsTableCompanion(
      id: id ?? this.id,
      key: key ?? this.key,
      title: title ?? this.title,
      category: category ?? this.category,
      scheduleType: scheduleType ?? this.scheduleType,
      targetCount: targetCount ?? this.targetCount,
      isArchived: isArchived ?? this.isArchived,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (scheduleType.present) {
      map['schedule_type'] = Variable<String>(scheduleType.value);
    }
    if (targetCount.present) {
      map['target_count'] = Variable<int>(targetCount.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineDefinitionsTableCompanion(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('scheduleType: $scheduleType, ')
          ..write('targetCount: $targetCount, ')
          ..write('isArchived: $isArchived, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $RoutineLogsTableTable extends RoutineLogsTable
    with TableInfo<$RoutineLogsTableTable, RoutineLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineLogsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<int> routineId = GeneratedColumn<int>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routine_definitions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedCountMeta = const VerificationMeta(
    'completedCount',
  );
  @override
  late final GeneratedColumn<int> completedCount = GeneratedColumn<int>(
    'completed_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routineId,
    dateKey,
    completedCount,
    note,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('completed_count')) {
      context.handle(
        _completedCountMeta,
        completedCount.isAcceptableOrUnknown(
          data['completed_count']!,
          _completedCountMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {routineId, dateKey},
  ];
  @override
  RoutineLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}routine_id'],
      )!,
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      completedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_count'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $RoutineLogsTableTable createAlias(String alias) {
    return $RoutineLogsTableTable(attachedDatabase, alias);
  }
}

class RoutineLogRow extends DataClass implements Insertable<RoutineLogRow> {
  final int id;
  final int routineId;

  /// ISO calendar date formatted as `YYYY-MM-DD`.
  final String dateKey;
  final int completedCount;
  final String? note;
  final DateTime updatedAt;
  const RoutineLogRow({
    required this.id,
    required this.routineId,
    required this.dateKey,
    required this.completedCount,
    this.note,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['routine_id'] = Variable<int>(routineId);
    map['date_key'] = Variable<String>(dateKey);
    map['completed_count'] = Variable<int>(completedCount);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RoutineLogsTableCompanion toCompanion(bool nullToAbsent) {
    return RoutineLogsTableCompanion(
      id: Value(id),
      routineId: Value(routineId),
      dateKey: Value(dateKey),
      completedCount: Value(completedCount),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      updatedAt: Value(updatedAt),
    );
  }

  factory RoutineLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineLogRow(
      id: serializer.fromJson<int>(json['id']),
      routineId: serializer.fromJson<int>(json['routineId']),
      dateKey: serializer.fromJson<String>(json['dateKey']),
      completedCount: serializer.fromJson<int>(json['completedCount']),
      note: serializer.fromJson<String?>(json['note']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'routineId': serializer.toJson<int>(routineId),
      'dateKey': serializer.toJson<String>(dateKey),
      'completedCount': serializer.toJson<int>(completedCount),
      'note': serializer.toJson<String?>(note),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RoutineLogRow copyWith({
    int? id,
    int? routineId,
    String? dateKey,
    int? completedCount,
    Value<String?> note = const Value.absent(),
    DateTime? updatedAt,
  }) => RoutineLogRow(
    id: id ?? this.id,
    routineId: routineId ?? this.routineId,
    dateKey: dateKey ?? this.dateKey,
    completedCount: completedCount ?? this.completedCount,
    note: note.present ? note.value : this.note,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RoutineLogRow copyWithCompanion(RoutineLogsTableCompanion data) {
    return RoutineLogRow(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      completedCount: data.completedCount.present
          ? data.completedCount.value
          : this.completedCount,
      note: data.note.present ? data.note.value : this.note,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineLogRow(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('dateKey: $dateKey, ')
          ..write('completedCount: $completedCount, ')
          ..write('note: $note, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, routineId, dateKey, completedCount, note, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineLogRow &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.dateKey == this.dateKey &&
          other.completedCount == this.completedCount &&
          other.note == this.note &&
          other.updatedAt == this.updatedAt);
}

class RoutineLogsTableCompanion extends UpdateCompanion<RoutineLogRow> {
  final Value<int> id;
  final Value<int> routineId;
  final Value<String> dateKey;
  final Value<int> completedCount;
  final Value<String?> note;
  final Value<DateTime> updatedAt;
  const RoutineLogsTableCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.completedCount = const Value.absent(),
    this.note = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  RoutineLogsTableCompanion.insert({
    this.id = const Value.absent(),
    required int routineId,
    required String dateKey,
    this.completedCount = const Value.absent(),
    this.note = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : routineId = Value(routineId),
       dateKey = Value(dateKey);
  static Insertable<RoutineLogRow> custom({
    Expression<int>? id,
    Expression<int>? routineId,
    Expression<String>? dateKey,
    Expression<int>? completedCount,
    Expression<String>? note,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (dateKey != null) 'date_key': dateKey,
      if (completedCount != null) 'completed_count': completedCount,
      if (note != null) 'note': note,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  RoutineLogsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? routineId,
    Value<String>? dateKey,
    Value<int>? completedCount,
    Value<String?>? note,
    Value<DateTime>? updatedAt,
  }) {
    return RoutineLogsTableCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      dateKey: dateKey ?? this.dateKey,
      completedCount: completedCount ?? this.completedCount,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<int>(routineId.value);
    }
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (completedCount.present) {
      map['completed_count'] = Variable<int>(completedCount.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineLogsTableCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('dateKey: $dateKey, ')
          ..write('completedCount: $completedCount, ')
          ..write('note: $note, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $BookmarksTableTable extends BookmarksTable
    with TableInfo<$BookmarksTableTable, BookmarkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refKeyMeta = const VerificationMeta('refKey');
  @override
  late final GeneratedColumn<String> refKey = GeneratedColumn<String>(
    'ref_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    refKey,
    label,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookmarkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('ref_key')) {
      context.handle(
        _refKeyMeta,
        refKey.isAcceptableOrUnknown(data['ref_key']!, _refKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_refKeyMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {type, refKey},
  ];
  @override
  BookmarkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookmarkRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      refKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_key'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BookmarksTableTable createAlias(String alias) {
    return $BookmarksTableTable(attachedDatabase, alias);
  }
}

class BookmarkRow extends DataClass implements Insertable<BookmarkRow> {
  final int id;

  /// `quran` | `hadith` | `adhkar`
  final String type;

  /// Stable reference key (e.g. `18:10`, `bukhari:1`, `morning:4`).
  final String refKey;
  final String label;
  final String? note;
  final DateTime createdAt;
  const BookmarkRow({
    required this.id,
    required this.type,
    required this.refKey,
    required this.label,
    this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['type'] = Variable<String>(type);
    map['ref_key'] = Variable<String>(refKey);
    map['label'] = Variable<String>(label);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BookmarksTableCompanion toCompanion(bool nullToAbsent) {
    return BookmarksTableCompanion(
      id: Value(id),
      type: Value(type),
      refKey: Value(refKey),
      label: Value(label),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory BookmarkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookmarkRow(
      id: serializer.fromJson<int>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      refKey: serializer.fromJson<String>(json['refKey']),
      label: serializer.fromJson<String>(json['label']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(type),
      'refKey': serializer.toJson<String>(refKey),
      'label': serializer.toJson<String>(label),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BookmarkRow copyWith({
    int? id,
    String? type,
    String? refKey,
    String? label,
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
  }) => BookmarkRow(
    id: id ?? this.id,
    type: type ?? this.type,
    refKey: refKey ?? this.refKey,
    label: label ?? this.label,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  BookmarkRow copyWithCompanion(BookmarksTableCompanion data) {
    return BookmarkRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      refKey: data.refKey.present ? data.refKey.value : this.refKey,
      label: data.label.present ? data.label.value : this.label,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookmarkRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('refKey: $refKey, ')
          ..write('label: $label, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, type, refKey, label, note, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookmarkRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.refKey == this.refKey &&
          other.label == this.label &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class BookmarksTableCompanion extends UpdateCompanion<BookmarkRow> {
  final Value<int> id;
  final Value<String> type;
  final Value<String> refKey;
  final Value<String> label;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  const BookmarksTableCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.refKey = const Value.absent(),
    this.label = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BookmarksTableCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    required String refKey,
    required String label,
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : type = Value(type),
       refKey = Value(refKey),
       label = Value(label);
  static Insertable<BookmarkRow> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<String>? refKey,
    Expression<String>? label,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (refKey != null) 'ref_key': refKey,
      if (label != null) 'label': label,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BookmarksTableCompanion copyWith({
    Value<int>? id,
    Value<String>? type,
    Value<String>? refKey,
    Value<String>? label,
    Value<String?>? note,
    Value<DateTime>? createdAt,
  }) {
    return BookmarksTableCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      refKey: refKey ?? this.refKey,
      label: label ?? this.label,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (refKey.present) {
      map['ref_key'] = Variable<String>(refKey.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksTableCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('refKey: $refKey, ')
          ..write('label: $label, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $InstalledPacksTableTable extends InstalledPacksTable
    with TableInfo<$InstalledPacksTableTable, InstalledPackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InstalledPacksTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packIdMeta = const VerificationMeta('packId');
  @override
  late final GeneratedColumn<String> packId = GeneratedColumn<String>(
    'pack_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localFilePathMeta = const VerificationMeta(
    'localFilePath',
  );
  @override
  late final GeneratedColumn<String> localFilePath = GeneratedColumn<String>(
    'local_file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _installedAtMeta = const VerificationMeta(
    'installedAt',
  );
  @override
  late final GeneratedColumn<DateTime> installedAt = GeneratedColumn<DateTime>(
    'installed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    packId,
    category,
    title,
    language,
    version,
    localFilePath,
    sizeBytes,
    sha256,
    installedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'installed_packs';
  @override
  VerificationContext validateIntegrity(
    Insertable<InstalledPackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pack_id')) {
      context.handle(
        _packIdMeta,
        packId.isAcceptableOrUnknown(data['pack_id']!, _packIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packIdMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('local_file_path')) {
      context.handle(
        _localFilePathMeta,
        localFilePath.isAcceptableOrUnknown(
          data['local_file_path']!,
          _localFilePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localFilePathMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('installed_at')) {
      context.handle(
        _installedAtMeta,
        installedAt.isAcceptableOrUnknown(
          data['installed_at']!,
          _installedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packId};
  @override
  InstalledPackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InstalledPackRow(
      packId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pack_id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      localFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_file_path'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      installedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}installed_at'],
      )!,
    );
  }

  @override
  $InstalledPacksTableTable createAlias(String alias) {
    return $InstalledPacksTableTable(attachedDatabase, alias);
  }
}

class InstalledPackRow extends DataClass
    implements Insertable<InstalledPackRow> {
  final String packId;

  /// `quran_text` | `quran_translation` | `hadith`
  final String category;
  final String title;
  final String language;
  final String version;
  final String localFilePath;
  final int sizeBytes;
  final String sha256;
  final DateTime installedAt;
  const InstalledPackRow({
    required this.packId,
    required this.category,
    required this.title,
    required this.language,
    required this.version,
    required this.localFilePath,
    required this.sizeBytes,
    required this.sha256,
    required this.installedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pack_id'] = Variable<String>(packId);
    map['category'] = Variable<String>(category);
    map['title'] = Variable<String>(title);
    map['language'] = Variable<String>(language);
    map['version'] = Variable<String>(version);
    map['local_file_path'] = Variable<String>(localFilePath);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['sha256'] = Variable<String>(sha256);
    map['installed_at'] = Variable<DateTime>(installedAt);
    return map;
  }

  InstalledPacksTableCompanion toCompanion(bool nullToAbsent) {
    return InstalledPacksTableCompanion(
      packId: Value(packId),
      category: Value(category),
      title: Value(title),
      language: Value(language),
      version: Value(version),
      localFilePath: Value(localFilePath),
      sizeBytes: Value(sizeBytes),
      sha256: Value(sha256),
      installedAt: Value(installedAt),
    );
  }

  factory InstalledPackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InstalledPackRow(
      packId: serializer.fromJson<String>(json['packId']),
      category: serializer.fromJson<String>(json['category']),
      title: serializer.fromJson<String>(json['title']),
      language: serializer.fromJson<String>(json['language']),
      version: serializer.fromJson<String>(json['version']),
      localFilePath: serializer.fromJson<String>(json['localFilePath']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      sha256: serializer.fromJson<String>(json['sha256']),
      installedAt: serializer.fromJson<DateTime>(json['installedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'packId': serializer.toJson<String>(packId),
      'category': serializer.toJson<String>(category),
      'title': serializer.toJson<String>(title),
      'language': serializer.toJson<String>(language),
      'version': serializer.toJson<String>(version),
      'localFilePath': serializer.toJson<String>(localFilePath),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'sha256': serializer.toJson<String>(sha256),
      'installedAt': serializer.toJson<DateTime>(installedAt),
    };
  }

  InstalledPackRow copyWith({
    String? packId,
    String? category,
    String? title,
    String? language,
    String? version,
    String? localFilePath,
    int? sizeBytes,
    String? sha256,
    DateTime? installedAt,
  }) => InstalledPackRow(
    packId: packId ?? this.packId,
    category: category ?? this.category,
    title: title ?? this.title,
    language: language ?? this.language,
    version: version ?? this.version,
    localFilePath: localFilePath ?? this.localFilePath,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    sha256: sha256 ?? this.sha256,
    installedAt: installedAt ?? this.installedAt,
  );
  InstalledPackRow copyWithCompanion(InstalledPacksTableCompanion data) {
    return InstalledPackRow(
      packId: data.packId.present ? data.packId.value : this.packId,
      category: data.category.present ? data.category.value : this.category,
      title: data.title.present ? data.title.value : this.title,
      language: data.language.present ? data.language.value : this.language,
      version: data.version.present ? data.version.value : this.version,
      localFilePath: data.localFilePath.present
          ? data.localFilePath.value
          : this.localFilePath,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      installedAt: data.installedAt.present
          ? data.installedAt.value
          : this.installedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InstalledPackRow(')
          ..write('packId: $packId, ')
          ..write('category: $category, ')
          ..write('title: $title, ')
          ..write('language: $language, ')
          ..write('version: $version, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('installedAt: $installedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    packId,
    category,
    title,
    language,
    version,
    localFilePath,
    sizeBytes,
    sha256,
    installedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InstalledPackRow &&
          other.packId == this.packId &&
          other.category == this.category &&
          other.title == this.title &&
          other.language == this.language &&
          other.version == this.version &&
          other.localFilePath == this.localFilePath &&
          other.sizeBytes == this.sizeBytes &&
          other.sha256 == this.sha256 &&
          other.installedAt == this.installedAt);
}

class InstalledPacksTableCompanion extends UpdateCompanion<InstalledPackRow> {
  final Value<String> packId;
  final Value<String> category;
  final Value<String> title;
  final Value<String> language;
  final Value<String> version;
  final Value<String> localFilePath;
  final Value<int> sizeBytes;
  final Value<String> sha256;
  final Value<DateTime> installedAt;
  final Value<int> rowid;
  const InstalledPacksTableCompanion({
    this.packId = const Value.absent(),
    this.category = const Value.absent(),
    this.title = const Value.absent(),
    this.language = const Value.absent(),
    this.version = const Value.absent(),
    this.localFilePath = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.installedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InstalledPacksTableCompanion.insert({
    required String packId,
    required String category,
    required String title,
    required String language,
    required String version,
    required String localFilePath,
    required int sizeBytes,
    required String sha256,
    this.installedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : packId = Value(packId),
       category = Value(category),
       title = Value(title),
       language = Value(language),
       version = Value(version),
       localFilePath = Value(localFilePath),
       sizeBytes = Value(sizeBytes),
       sha256 = Value(sha256);
  static Insertable<InstalledPackRow> custom({
    Expression<String>? packId,
    Expression<String>? category,
    Expression<String>? title,
    Expression<String>? language,
    Expression<String>? version,
    Expression<String>? localFilePath,
    Expression<int>? sizeBytes,
    Expression<String>? sha256,
    Expression<DateTime>? installedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packId != null) 'pack_id': packId,
      if (category != null) 'category': category,
      if (title != null) 'title': title,
      if (language != null) 'language': language,
      if (version != null) 'version': version,
      if (localFilePath != null) 'local_file_path': localFilePath,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (sha256 != null) 'sha256': sha256,
      if (installedAt != null) 'installed_at': installedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InstalledPacksTableCompanion copyWith({
    Value<String>? packId,
    Value<String>? category,
    Value<String>? title,
    Value<String>? language,
    Value<String>? version,
    Value<String>? localFilePath,
    Value<int>? sizeBytes,
    Value<String>? sha256,
    Value<DateTime>? installedAt,
    Value<int>? rowid,
  }) {
    return InstalledPacksTableCompanion(
      packId: packId ?? this.packId,
      category: category ?? this.category,
      title: title ?? this.title,
      language: language ?? this.language,
      version: version ?? this.version,
      localFilePath: localFilePath ?? this.localFilePath,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      sha256: sha256 ?? this.sha256,
      installedAt: installedAt ?? this.installedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packId.present) {
      map['pack_id'] = Variable<String>(packId.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (localFilePath.present) {
      map['local_file_path'] = Variable<String>(localFilePath.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (installedAt.present) {
      map['installed_at'] = Variable<DateTime>(installedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InstalledPacksTableCompanion(')
          ..write('packId: $packId, ')
          ..write('category: $category, ')
          ..write('title: $title, ')
          ..write('language: $language, ')
          ..write('version: $version, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('installedAt: $installedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedPlacesTableTable extends CachedPlacesTable
    with TableInfo<$CachedPlacesTableTable, CachedPlaceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedPlacesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _osmIdMeta = const VerificationMeta('osmId');
  @override
  late final GeneratedColumn<String> osmId = GeneratedColumn<String>(
    'osm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openingHoursMeta = const VerificationMeta(
    'openingHours',
  );
  @override
  late final GeneratedColumn<String> openingHours = GeneratedColumn<String>(
    'opening_hours',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    osmId,
    type,
    name,
    lat,
    lng,
    address,
    openingHours,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_places';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedPlaceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('osm_id')) {
      context.handle(
        _osmIdMeta,
        osmId.isAcceptableOrUnknown(data['osm_id']!, _osmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_osmIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    } else if (isInserting) {
      context.missing(_lngMeta);
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('opening_hours')) {
      context.handle(
        _openingHoursMeta,
        openingHours.isAcceptableOrUnknown(
          data['opening_hours']!,
          _openingHoursMeta,
        ),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {osmId};
  @override
  CachedPlaceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedPlaceRow(
      osmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}osm_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      openingHours: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opening_hours'],
      ),
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $CachedPlacesTableTable createAlias(String alias) {
    return $CachedPlacesTableTable(attachedDatabase, alias);
  }
}

class CachedPlaceRow extends DataClass implements Insertable<CachedPlaceRow> {
  final String osmId;

  /// `mosque` | `halal_food` | `halal_shop`
  final String type;
  final String name;
  final double lat;
  final double lng;
  final String? address;
  final String? openingHours;
  final DateTime fetchedAt;
  const CachedPlaceRow({
    required this.osmId,
    required this.type,
    required this.name,
    required this.lat,
    required this.lng,
    this.address,
    this.openingHours,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['osm_id'] = Variable<String>(osmId);
    map['type'] = Variable<String>(type);
    map['name'] = Variable<String>(name);
    map['lat'] = Variable<double>(lat);
    map['lng'] = Variable<double>(lng);
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || openingHours != null) {
      map['opening_hours'] = Variable<String>(openingHours);
    }
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  CachedPlacesTableCompanion toCompanion(bool nullToAbsent) {
    return CachedPlacesTableCompanion(
      osmId: Value(osmId),
      type: Value(type),
      name: Value(name),
      lat: Value(lat),
      lng: Value(lng),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      openingHours: openingHours == null && nullToAbsent
          ? const Value.absent()
          : Value(openingHours),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CachedPlaceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedPlaceRow(
      osmId: serializer.fromJson<String>(json['osmId']),
      type: serializer.fromJson<String>(json['type']),
      name: serializer.fromJson<String>(json['name']),
      lat: serializer.fromJson<double>(json['lat']),
      lng: serializer.fromJson<double>(json['lng']),
      address: serializer.fromJson<String?>(json['address']),
      openingHours: serializer.fromJson<String?>(json['openingHours']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'osmId': serializer.toJson<String>(osmId),
      'type': serializer.toJson<String>(type),
      'name': serializer.toJson<String>(name),
      'lat': serializer.toJson<double>(lat),
      'lng': serializer.toJson<double>(lng),
      'address': serializer.toJson<String?>(address),
      'openingHours': serializer.toJson<String?>(openingHours),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  CachedPlaceRow copyWith({
    String? osmId,
    String? type,
    String? name,
    double? lat,
    double? lng,
    Value<String?> address = const Value.absent(),
    Value<String?> openingHours = const Value.absent(),
    DateTime? fetchedAt,
  }) => CachedPlaceRow(
    osmId: osmId ?? this.osmId,
    type: type ?? this.type,
    name: name ?? this.name,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    address: address.present ? address.value : this.address,
    openingHours: openingHours.present ? openingHours.value : this.openingHours,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  CachedPlaceRow copyWithCompanion(CachedPlacesTableCompanion data) {
    return CachedPlaceRow(
      osmId: data.osmId.present ? data.osmId.value : this.osmId,
      type: data.type.present ? data.type.value : this.type,
      name: data.name.present ? data.name.value : this.name,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      address: data.address.present ? data.address.value : this.address,
      openingHours: data.openingHours.present
          ? data.openingHours.value
          : this.openingHours,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedPlaceRow(')
          ..write('osmId: $osmId, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('address: $address, ')
          ..write('openingHours: $openingHours, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    osmId,
    type,
    name,
    lat,
    lng,
    address,
    openingHours,
    fetchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedPlaceRow &&
          other.osmId == this.osmId &&
          other.type == this.type &&
          other.name == this.name &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.address == this.address &&
          other.openingHours == this.openingHours &&
          other.fetchedAt == this.fetchedAt);
}

class CachedPlacesTableCompanion extends UpdateCompanion<CachedPlaceRow> {
  final Value<String> osmId;
  final Value<String> type;
  final Value<String> name;
  final Value<double> lat;
  final Value<double> lng;
  final Value<String?> address;
  final Value<String?> openingHours;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const CachedPlacesTableCompanion({
    this.osmId = const Value.absent(),
    this.type = const Value.absent(),
    this.name = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.address = const Value.absent(),
    this.openingHours = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedPlacesTableCompanion.insert({
    required String osmId,
    required String type,
    required String name,
    required double lat,
    required double lng,
    this.address = const Value.absent(),
    this.openingHours = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : osmId = Value(osmId),
       type = Value(type),
       name = Value(name),
       lat = Value(lat),
       lng = Value(lng);
  static Insertable<CachedPlaceRow> custom({
    Expression<String>? osmId,
    Expression<String>? type,
    Expression<String>? name,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<String>? address,
    Expression<String>? openingHours,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (osmId != null) 'osm_id': osmId,
      if (type != null) 'type': type,
      if (name != null) 'name': name,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (address != null) 'address': address,
      if (openingHours != null) 'opening_hours': openingHours,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedPlacesTableCompanion copyWith({
    Value<String>? osmId,
    Value<String>? type,
    Value<String>? name,
    Value<double>? lat,
    Value<double>? lng,
    Value<String?>? address,
    Value<String?>? openingHours,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return CachedPlacesTableCompanion(
      osmId: osmId ?? this.osmId,
      type: type ?? this.type,
      name: name ?? this.name,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      address: address ?? this.address,
      openingHours: openingHours ?? this.openingHours,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (osmId.present) {
      map['osm_id'] = Variable<String>(osmId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (openingHours.present) {
      map['opening_hours'] = Variable<String>(openingHours.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedPlacesTableCompanion(')
          ..write('osmId: $osmId, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('address: $address, ')
          ..write('openingHours: $openingHours, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UserSettingsTableTable userSettingsTable =
      $UserSettingsTableTable(this);
  late final $RoutineDefinitionsTableTable routineDefinitionsTable =
      $RoutineDefinitionsTableTable(this);
  late final $RoutineLogsTableTable routineLogsTable = $RoutineLogsTableTable(
    this,
  );
  late final $BookmarksTableTable bookmarksTable = $BookmarksTableTable(this);
  late final $InstalledPacksTableTable installedPacksTable =
      $InstalledPacksTableTable(this);
  late final $CachedPlacesTableTable cachedPlacesTable =
      $CachedPlacesTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    userSettingsTable,
    routineDefinitionsTable,
    routineLogsTable,
    bookmarksTable,
    installedPacksTable,
    cachedPlacesTable,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'routine_definitions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('routine_logs', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$UserSettingsTableTableCreateCompanionBuilder =
    UserSettingsTableCompanion Function({
      Value<int> id,
      Value<String> calculationMethod,
      Value<String> madhab,
      Value<double?> customFajrAngle,
      Value<double?> customIshaAngle,
      Value<int> hijriOffset,
      Value<String> preferredQuranScript,
      Value<String> translationLang,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<String?> cityName,
      Value<String> themeMode,
      Value<String> locale,
      Value<bool> fajrReminder,
      Value<bool> dhuhrReminder,
      Value<bool> asrReminder,
      Value<bool> maghribReminder,
      Value<bool> ishaReminder,
      Value<bool> adhkarMorningReminder,
      Value<bool> adhkarEveningReminder,
      Value<bool> fastingReminder,
      Value<DateTime> updatedAt,
    });
typedef $$UserSettingsTableTableUpdateCompanionBuilder =
    UserSettingsTableCompanion Function({
      Value<int> id,
      Value<String> calculationMethod,
      Value<String> madhab,
      Value<double?> customFajrAngle,
      Value<double?> customIshaAngle,
      Value<int> hijriOffset,
      Value<String> preferredQuranScript,
      Value<String> translationLang,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<String?> cityName,
      Value<String> themeMode,
      Value<String> locale,
      Value<bool> fajrReminder,
      Value<bool> dhuhrReminder,
      Value<bool> asrReminder,
      Value<bool> maghribReminder,
      Value<bool> ishaReminder,
      Value<bool> adhkarMorningReminder,
      Value<bool> adhkarEveningReminder,
      Value<bool> fastingReminder,
      Value<DateTime> updatedAt,
    });

class $$UserSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $UserSettingsTableTable> {
  $$UserSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get calculationMethod => $composableBuilder(
    column: $table.calculationMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get madhab => $composableBuilder(
    column: $table.madhab,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get customFajrAngle => $composableBuilder(
    column: $table.customFajrAngle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get customIshaAngle => $composableBuilder(
    column: $table.customIshaAngle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hijriOffset => $composableBuilder(
    column: $table.hijriOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredQuranScript => $composableBuilder(
    column: $table.preferredQuranScript,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translationLang => $composableBuilder(
    column: $table.translationLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cityName => $composableBuilder(
    column: $table.cityName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fajrReminder => $composableBuilder(
    column: $table.fajrReminder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dhuhrReminder => $composableBuilder(
    column: $table.dhuhrReminder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get asrReminder => $composableBuilder(
    column: $table.asrReminder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get maghribReminder => $composableBuilder(
    column: $table.maghribReminder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ishaReminder => $composableBuilder(
    column: $table.ishaReminder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get adhkarMorningReminder => $composableBuilder(
    column: $table.adhkarMorningReminder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get adhkarEveningReminder => $composableBuilder(
    column: $table.adhkarEveningReminder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fastingReminder => $composableBuilder(
    column: $table.fastingReminder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $UserSettingsTableTable> {
  $$UserSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get calculationMethod => $composableBuilder(
    column: $table.calculationMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get madhab => $composableBuilder(
    column: $table.madhab,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get customFajrAngle => $composableBuilder(
    column: $table.customFajrAngle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get customIshaAngle => $composableBuilder(
    column: $table.customIshaAngle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hijriOffset => $composableBuilder(
    column: $table.hijriOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredQuranScript => $composableBuilder(
    column: $table.preferredQuranScript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translationLang => $composableBuilder(
    column: $table.translationLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cityName => $composableBuilder(
    column: $table.cityName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fajrReminder => $composableBuilder(
    column: $table.fajrReminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dhuhrReminder => $composableBuilder(
    column: $table.dhuhrReminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get asrReminder => $composableBuilder(
    column: $table.asrReminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get maghribReminder => $composableBuilder(
    column: $table.maghribReminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ishaReminder => $composableBuilder(
    column: $table.ishaReminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get adhkarMorningReminder => $composableBuilder(
    column: $table.adhkarMorningReminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get adhkarEveningReminder => $composableBuilder(
    column: $table.adhkarEveningReminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fastingReminder => $composableBuilder(
    column: $table.fastingReminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserSettingsTableTable> {
  $$UserSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get calculationMethod => $composableBuilder(
    column: $table.calculationMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get madhab =>
      $composableBuilder(column: $table.madhab, builder: (column) => column);

  GeneratedColumn<double> get customFajrAngle => $composableBuilder(
    column: $table.customFajrAngle,
    builder: (column) => column,
  );

  GeneratedColumn<double> get customIshaAngle => $composableBuilder(
    column: $table.customIshaAngle,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hijriOffset => $composableBuilder(
    column: $table.hijriOffset,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preferredQuranScript => $composableBuilder(
    column: $table.preferredQuranScript,
    builder: (column) => column,
  );

  GeneratedColumn<String> get translationLang => $composableBuilder(
    column: $table.translationLang,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<String> get cityName =>
      $composableBuilder(column: $table.cityName, builder: (column) => column);

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<String> get locale =>
      $composableBuilder(column: $table.locale, builder: (column) => column);

  GeneratedColumn<bool> get fajrReminder => $composableBuilder(
    column: $table.fajrReminder,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get dhuhrReminder => $composableBuilder(
    column: $table.dhuhrReminder,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get asrReminder => $composableBuilder(
    column: $table.asrReminder,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get maghribReminder => $composableBuilder(
    column: $table.maghribReminder,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get ishaReminder => $composableBuilder(
    column: $table.ishaReminder,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get adhkarMorningReminder => $composableBuilder(
    column: $table.adhkarMorningReminder,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get adhkarEveningReminder => $composableBuilder(
    column: $table.adhkarEveningReminder,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get fastingReminder => $composableBuilder(
    column: $table.fastingReminder,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserSettingsTableTable,
          UserSettingsRow,
          $$UserSettingsTableTableFilterComposer,
          $$UserSettingsTableTableOrderingComposer,
          $$UserSettingsTableTableAnnotationComposer,
          $$UserSettingsTableTableCreateCompanionBuilder,
          $$UserSettingsTableTableUpdateCompanionBuilder,
          (
            UserSettingsRow,
            BaseReferences<
              _$AppDatabase,
              $UserSettingsTableTable,
              UserSettingsRow
            >,
          ),
          UserSettingsRow,
          PrefetchHooks Function()
        > {
  $$UserSettingsTableTableTableManager(
    _$AppDatabase db,
    $UserSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserSettingsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> calculationMethod = const Value.absent(),
                Value<String> madhab = const Value.absent(),
                Value<double?> customFajrAngle = const Value.absent(),
                Value<double?> customIshaAngle = const Value.absent(),
                Value<int> hijriOffset = const Value.absent(),
                Value<String> preferredQuranScript = const Value.absent(),
                Value<String> translationLang = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<String?> cityName = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> locale = const Value.absent(),
                Value<bool> fajrReminder = const Value.absent(),
                Value<bool> dhuhrReminder = const Value.absent(),
                Value<bool> asrReminder = const Value.absent(),
                Value<bool> maghribReminder = const Value.absent(),
                Value<bool> ishaReminder = const Value.absent(),
                Value<bool> adhkarMorningReminder = const Value.absent(),
                Value<bool> adhkarEveningReminder = const Value.absent(),
                Value<bool> fastingReminder = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => UserSettingsTableCompanion(
                id: id,
                calculationMethod: calculationMethod,
                madhab: madhab,
                customFajrAngle: customFajrAngle,
                customIshaAngle: customIshaAngle,
                hijriOffset: hijriOffset,
                preferredQuranScript: preferredQuranScript,
                translationLang: translationLang,
                latitude: latitude,
                longitude: longitude,
                cityName: cityName,
                themeMode: themeMode,
                locale: locale,
                fajrReminder: fajrReminder,
                dhuhrReminder: dhuhrReminder,
                asrReminder: asrReminder,
                maghribReminder: maghribReminder,
                ishaReminder: ishaReminder,
                adhkarMorningReminder: adhkarMorningReminder,
                adhkarEveningReminder: adhkarEveningReminder,
                fastingReminder: fastingReminder,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> calculationMethod = const Value.absent(),
                Value<String> madhab = const Value.absent(),
                Value<double?> customFajrAngle = const Value.absent(),
                Value<double?> customIshaAngle = const Value.absent(),
                Value<int> hijriOffset = const Value.absent(),
                Value<String> preferredQuranScript = const Value.absent(),
                Value<String> translationLang = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<String?> cityName = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> locale = const Value.absent(),
                Value<bool> fajrReminder = const Value.absent(),
                Value<bool> dhuhrReminder = const Value.absent(),
                Value<bool> asrReminder = const Value.absent(),
                Value<bool> maghribReminder = const Value.absent(),
                Value<bool> ishaReminder = const Value.absent(),
                Value<bool> adhkarMorningReminder = const Value.absent(),
                Value<bool> adhkarEveningReminder = const Value.absent(),
                Value<bool> fastingReminder = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => UserSettingsTableCompanion.insert(
                id: id,
                calculationMethod: calculationMethod,
                madhab: madhab,
                customFajrAngle: customFajrAngle,
                customIshaAngle: customIshaAngle,
                hijriOffset: hijriOffset,
                preferredQuranScript: preferredQuranScript,
                translationLang: translationLang,
                latitude: latitude,
                longitude: longitude,
                cityName: cityName,
                themeMode: themeMode,
                locale: locale,
                fajrReminder: fajrReminder,
                dhuhrReminder: dhuhrReminder,
                asrReminder: asrReminder,
                maghribReminder: maghribReminder,
                ishaReminder: ishaReminder,
                adhkarMorningReminder: adhkarMorningReminder,
                adhkarEveningReminder: adhkarEveningReminder,
                fastingReminder: fastingReminder,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserSettingsTableTable, UserSettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UserSettingsTableTable,
                    UserSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserSettingsTableTable,
      UserSettingsRow,
      $$UserSettingsTableTableFilterComposer,
      $$UserSettingsTableTableOrderingComposer,
      $$UserSettingsTableTableAnnotationComposer,
      $$UserSettingsTableTableCreateCompanionBuilder,
      $$UserSettingsTableTableUpdateCompanionBuilder,
      (
        UserSettingsRow,
        BaseReferences<_$AppDatabase, $UserSettingsTableTable, UserSettingsRow>,
      ),
      UserSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$RoutineDefinitionsTableTableCreateCompanionBuilder =
    RoutineDefinitionsTableCompanion Function({
      Value<int> id,
      Value<String?> key,
      required String title,
      required String category,
      Value<String> scheduleType,
      Value<int> targetCount,
      Value<bool> isArchived,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
    });
typedef $$RoutineDefinitionsTableTableUpdateCompanionBuilder =
    RoutineDefinitionsTableCompanion Function({
      Value<int> id,
      Value<String?> key,
      Value<String> title,
      Value<String> category,
      Value<String> scheduleType,
      Value<int> targetCount,
      Value<bool> isArchived,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
    });

final class $$RoutineDefinitionsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $RoutineDefinitionsTableTable,
          RoutineDefinitionRow
        > {
  $$RoutineDefinitionsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$RoutineLogsTableTable, List<RoutineLogRow>>
  _routineLogsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.routineLogsTable,
    aliasName: 'routine_definitions__id__routine_logs__routine_id',
  );

  $$RoutineLogsTableTableProcessedTableManager get routineLogsTableRefs {
    final manager = $$RoutineLogsTableTableTableManager(
      $_db,
      $_db.routineLogsTable,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _routineLogsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RoutineDefinitionsTableTableFilterComposer
    extends Composer<_$AppDatabase, $RoutineDefinitionsTableTable> {
  $$RoutineDefinitionsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduleType => $composableBuilder(
    column: $table.scheduleType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetCount => $composableBuilder(
    column: $table.targetCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> routineLogsTableRefs(
    Expression<bool> Function($$RoutineLogsTableTableFilterComposer f) f,
  ) {
    final $$RoutineLogsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineLogsTable,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineLogsTableTableFilterComposer(
            $db: $db,
            $table: $db.routineLogsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RoutineDefinitionsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutineDefinitionsTableTable> {
  $$RoutineDefinitionsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduleType => $composableBuilder(
    column: $table.scheduleType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetCount => $composableBuilder(
    column: $table.targetCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoutineDefinitionsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutineDefinitionsTableTable> {
  $$RoutineDefinitionsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get scheduleType => $composableBuilder(
    column: $table.scheduleType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetCount => $composableBuilder(
    column: $table.targetCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> routineLogsTableRefs<T extends Object>(
    Expression<T> Function($$RoutineLogsTableTableAnnotationComposer a) f,
  ) {
    final $$RoutineLogsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineLogsTable,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineLogsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.routineLogsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RoutineDefinitionsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineDefinitionsTableTable,
          RoutineDefinitionRow,
          $$RoutineDefinitionsTableTableFilterComposer,
          $$RoutineDefinitionsTableTableOrderingComposer,
          $$RoutineDefinitionsTableTableAnnotationComposer,
          $$RoutineDefinitionsTableTableCreateCompanionBuilder,
          $$RoutineDefinitionsTableTableUpdateCompanionBuilder,
          (RoutineDefinitionRow, $$RoutineDefinitionsTableTableReferences),
          RoutineDefinitionRow,
          PrefetchHooks Function({bool routineLogsTableRefs})
        > {
  $$RoutineDefinitionsTableTableTableManager(
    _$AppDatabase db,
    $RoutineDefinitionsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineDefinitionsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$RoutineDefinitionsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RoutineDefinitionsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> key = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> scheduleType = const Value.absent(),
                Value<int> targetCount = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RoutineDefinitionsTableCompanion(
                id: id,
                key: key,
                title: title,
                category: category,
                scheduleType: scheduleType,
                targetCount: targetCount,
                isArchived: isArchived,
                sortOrder: sortOrder,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> key = const Value.absent(),
                required String title,
                required String category,
                Value<String> scheduleType = const Value.absent(),
                Value<int> targetCount = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RoutineDefinitionsTableCompanion.insert(
                id: id,
                key: key,
                title: title,
                category: category,
                scheduleType: scheduleType,
                targetCount: targetCount,
                isArchived: isArchived,
                sortOrder: sortOrder,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $RoutineDefinitionsTableTable,
                    RoutineDefinitionRow
                  >(table),
                  $$RoutineDefinitionsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineLogsTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (routineLogsTableRefs) db.routineLogsTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (routineLogsTableRefs)
                    await $_getPrefetchedDataByColumns<
                      RoutineDefinitionRow,
                      $RoutineDefinitionsTableTable,
                      RoutineLogRow,
                      $RoutineLogsTableTable
                    >(
                      currentTable: table,
                      referencedTable: $$RoutineDefinitionsTableTableReferences
                          ._routineLogsTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$RoutineDefinitionsTableTableReferences(
                            db,
                            table,
                            p0,
                          ).routineLogsTableRefs,
                      currentColumn: 'id',
                      referencedColumn: 'routine_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RoutineDefinitionsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineDefinitionsTableTable,
      RoutineDefinitionRow,
      $$RoutineDefinitionsTableTableFilterComposer,
      $$RoutineDefinitionsTableTableOrderingComposer,
      $$RoutineDefinitionsTableTableAnnotationComposer,
      $$RoutineDefinitionsTableTableCreateCompanionBuilder,
      $$RoutineDefinitionsTableTableUpdateCompanionBuilder,
      (RoutineDefinitionRow, $$RoutineDefinitionsTableTableReferences),
      RoutineDefinitionRow,
      PrefetchHooks Function({bool routineLogsTableRefs})
    >;
typedef $$RoutineLogsTableTableCreateCompanionBuilder =
    RoutineLogsTableCompanion Function({
      Value<int> id,
      required int routineId,
      required String dateKey,
      Value<int> completedCount,
      Value<String?> note,
      Value<DateTime> updatedAt,
    });
typedef $$RoutineLogsTableTableUpdateCompanionBuilder =
    RoutineLogsTableCompanion Function({
      Value<int> id,
      Value<int> routineId,
      Value<String> dateKey,
      Value<int> completedCount,
      Value<String?> note,
      Value<DateTime> updatedAt,
    });

final class $$RoutineLogsTableTableReferences
    extends
        BaseReferences<_$AppDatabase, $RoutineLogsTableTable, RoutineLogRow> {
  $$RoutineLogsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RoutineDefinitionsTableTable _routineIdTable(_$AppDatabase db) => db
      .routineDefinitionsTable
      .createAlias('routine_logs__routine_id__routine_definitions__id');

  $$RoutineDefinitionsTableTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<int>('routine_id')!;

    final manager = $$RoutineDefinitionsTableTableTableManager(
      $_db,
      $_db.routineDefinitionsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RoutineLogsTableTableFilterComposer
    extends Composer<_$AppDatabase, $RoutineLogsTableTable> {
  $$RoutineLogsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedCount => $composableBuilder(
    column: $table.completedCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutineDefinitionsTableTableFilterComposer get routineId {
    final $$RoutineDefinitionsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.routineId,
          referencedTable: $db.routineDefinitionsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RoutineDefinitionsTableTableFilterComposer(
                $db: $db,
                $table: $db.routineDefinitionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$RoutineLogsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutineLogsTableTable> {
  $$RoutineLogsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedCount => $composableBuilder(
    column: $table.completedCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutineDefinitionsTableTableOrderingComposer get routineId {
    final $$RoutineDefinitionsTableTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.routineId,
          referencedTable: $db.routineDefinitionsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RoutineDefinitionsTableTableOrderingComposer(
                $db: $db,
                $table: $db.routineDefinitionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$RoutineLogsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutineLogsTableTable> {
  $$RoutineLogsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<int> get completedCount => $composableBuilder(
    column: $table.completedCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$RoutineDefinitionsTableTableAnnotationComposer get routineId {
    final $$RoutineDefinitionsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.routineId,
          referencedTable: $db.routineDefinitionsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RoutineDefinitionsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.routineDefinitionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$RoutineLogsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineLogsTableTable,
          RoutineLogRow,
          $$RoutineLogsTableTableFilterComposer,
          $$RoutineLogsTableTableOrderingComposer,
          $$RoutineLogsTableTableAnnotationComposer,
          $$RoutineLogsTableTableCreateCompanionBuilder,
          $$RoutineLogsTableTableUpdateCompanionBuilder,
          (RoutineLogRow, $$RoutineLogsTableTableReferences),
          RoutineLogRow,
          PrefetchHooks Function({bool routineId})
        > {
  $$RoutineLogsTableTableTableManager(
    _$AppDatabase db,
    $RoutineLogsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineLogsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutineLogsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutineLogsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> routineId = const Value.absent(),
                Value<String> dateKey = const Value.absent(),
                Value<int> completedCount = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => RoutineLogsTableCompanion(
                id: id,
                routineId: routineId,
                dateKey: dateKey,
                completedCount: completedCount,
                note: note,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int routineId,
                required String dateKey,
                Value<int> completedCount = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => RoutineLogsTableCompanion.insert(
                id: id,
                routineId: routineId,
                dateKey: dateKey,
                completedCount: completedCount,
                note: note,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutineLogsTableTable, RoutineLogRow>(table),
                  $$RoutineLogsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineId,
                        referencedTable: $$RoutineLogsTableTableReferences
                            ._routineIdTable(db),
                        referencedColumn: $$RoutineLogsTableTableReferences
                            ._routineIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RoutineLogsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineLogsTableTable,
      RoutineLogRow,
      $$RoutineLogsTableTableFilterComposer,
      $$RoutineLogsTableTableOrderingComposer,
      $$RoutineLogsTableTableAnnotationComposer,
      $$RoutineLogsTableTableCreateCompanionBuilder,
      $$RoutineLogsTableTableUpdateCompanionBuilder,
      (RoutineLogRow, $$RoutineLogsTableTableReferences),
      RoutineLogRow,
      PrefetchHooks Function({bool routineId})
    >;
typedef $$BookmarksTableTableCreateCompanionBuilder =
    BookmarksTableCompanion Function({
      Value<int> id,
      required String type,
      required String refKey,
      required String label,
      Value<String?> note,
      Value<DateTime> createdAt,
    });
typedef $$BookmarksTableTableUpdateCompanionBuilder =
    BookmarksTableCompanion Function({
      Value<int> id,
      Value<String> type,
      Value<String> refKey,
      Value<String> label,
      Value<String?> note,
      Value<DateTime> createdAt,
    });

class $$BookmarksTableTableFilterComposer
    extends Composer<_$AppDatabase, $BookmarksTableTable> {
  $$BookmarksTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refKey => $composableBuilder(
    column: $table.refKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookmarksTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BookmarksTableTable> {
  $$BookmarksTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refKey => $composableBuilder(
    column: $table.refKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookmarksTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookmarksTableTable> {
  $$BookmarksTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get refKey =>
      $composableBuilder(column: $table.refKey, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BookmarksTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookmarksTableTable,
          BookmarkRow,
          $$BookmarksTableTableFilterComposer,
          $$BookmarksTableTableOrderingComposer,
          $$BookmarksTableTableAnnotationComposer,
          $$BookmarksTableTableCreateCompanionBuilder,
          $$BookmarksTableTableUpdateCompanionBuilder,
          (
            BookmarkRow,
            BaseReferences<_$AppDatabase, $BookmarksTableTable, BookmarkRow>,
          ),
          BookmarkRow,
          PrefetchHooks Function()
        > {
  $$BookmarksTableTableTableManager(
    _$AppDatabase db,
    $BookmarksTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> refKey = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BookmarksTableCompanion(
                id: id,
                type: type,
                refKey: refKey,
                label: label,
                note: note,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String type,
                required String refKey,
                required String label,
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BookmarksTableCompanion.insert(
                id: id,
                type: type,
                refKey: refKey,
                label: label,
                note: note,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookmarksTableTable, BookmarkRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BookmarksTableTable,
                    BookmarkRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookmarksTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookmarksTableTable,
      BookmarkRow,
      $$BookmarksTableTableFilterComposer,
      $$BookmarksTableTableOrderingComposer,
      $$BookmarksTableTableAnnotationComposer,
      $$BookmarksTableTableCreateCompanionBuilder,
      $$BookmarksTableTableUpdateCompanionBuilder,
      (
        BookmarkRow,
        BaseReferences<_$AppDatabase, $BookmarksTableTable, BookmarkRow>,
      ),
      BookmarkRow,
      PrefetchHooks Function()
    >;
typedef $$InstalledPacksTableTableCreateCompanionBuilder =
    InstalledPacksTableCompanion Function({
      required String packId,
      required String category,
      required String title,
      required String language,
      required String version,
      required String localFilePath,
      required int sizeBytes,
      required String sha256,
      Value<DateTime> installedAt,
      Value<int> rowid,
    });
typedef $$InstalledPacksTableTableUpdateCompanionBuilder =
    InstalledPacksTableCompanion Function({
      Value<String> packId,
      Value<String> category,
      Value<String> title,
      Value<String> language,
      Value<String> version,
      Value<String> localFilePath,
      Value<int> sizeBytes,
      Value<String> sha256,
      Value<DateTime> installedAt,
      Value<int> rowid,
    });

class $$InstalledPacksTableTableFilterComposer
    extends Composer<_$AppDatabase, $InstalledPacksTableTable> {
  $$InstalledPacksTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get packId => $composableBuilder(
    column: $table.packId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InstalledPacksTableTableOrderingComposer
    extends Composer<_$AppDatabase, $InstalledPacksTableTable> {
  $$InstalledPacksTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get packId => $composableBuilder(
    column: $table.packId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InstalledPacksTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $InstalledPacksTableTable> {
  $$InstalledPacksTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get packId =>
      $composableBuilder(column: $table.packId, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => column,
  );
}

class $$InstalledPacksTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InstalledPacksTableTable,
          InstalledPackRow,
          $$InstalledPacksTableTableFilterComposer,
          $$InstalledPacksTableTableOrderingComposer,
          $$InstalledPacksTableTableAnnotationComposer,
          $$InstalledPacksTableTableCreateCompanionBuilder,
          $$InstalledPacksTableTableUpdateCompanionBuilder,
          (
            InstalledPackRow,
            BaseReferences<
              _$AppDatabase,
              $InstalledPacksTableTable,
              InstalledPackRow
            >,
          ),
          InstalledPackRow,
          PrefetchHooks Function()
        > {
  $$InstalledPacksTableTableTableManager(
    _$AppDatabase db,
    $InstalledPacksTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InstalledPacksTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InstalledPacksTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$InstalledPacksTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> packId = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<String> localFilePath = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<DateTime> installedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstalledPacksTableCompanion(
                packId: packId,
                category: category,
                title: title,
                language: language,
                version: version,
                localFilePath: localFilePath,
                sizeBytes: sizeBytes,
                sha256: sha256,
                installedAt: installedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packId,
                required String category,
                required String title,
                required String language,
                required String version,
                required String localFilePath,
                required int sizeBytes,
                required String sha256,
                Value<DateTime> installedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstalledPacksTableCompanion.insert(
                packId: packId,
                category: category,
                title: title,
                language: language,
                version: version,
                localFilePath: localFilePath,
                sizeBytes: sizeBytes,
                sha256: sha256,
                installedAt: installedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InstalledPacksTableTable, InstalledPackRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $InstalledPacksTableTable,
                    InstalledPackRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InstalledPacksTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InstalledPacksTableTable,
      InstalledPackRow,
      $$InstalledPacksTableTableFilterComposer,
      $$InstalledPacksTableTableOrderingComposer,
      $$InstalledPacksTableTableAnnotationComposer,
      $$InstalledPacksTableTableCreateCompanionBuilder,
      $$InstalledPacksTableTableUpdateCompanionBuilder,
      (
        InstalledPackRow,
        BaseReferences<
          _$AppDatabase,
          $InstalledPacksTableTable,
          InstalledPackRow
        >,
      ),
      InstalledPackRow,
      PrefetchHooks Function()
    >;
typedef $$CachedPlacesTableTableCreateCompanionBuilder =
    CachedPlacesTableCompanion Function({
      required String osmId,
      required String type,
      required String name,
      required double lat,
      required double lng,
      Value<String?> address,
      Value<String?> openingHours,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });
typedef $$CachedPlacesTableTableUpdateCompanionBuilder =
    CachedPlacesTableCompanion Function({
      Value<String> osmId,
      Value<String> type,
      Value<String> name,
      Value<double> lat,
      Value<double> lng,
      Value<String?> address,
      Value<String?> openingHours,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$CachedPlacesTableTableFilterComposer
    extends Composer<_$AppDatabase, $CachedPlacesTableTable> {
  $$CachedPlacesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get osmId => $composableBuilder(
    column: $table.osmId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get openingHours => $composableBuilder(
    column: $table.openingHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedPlacesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedPlacesTableTable> {
  $$CachedPlacesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get osmId => $composableBuilder(
    column: $table.osmId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get openingHours => $composableBuilder(
    column: $table.openingHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedPlacesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedPlacesTableTable> {
  $$CachedPlacesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get osmId =>
      $composableBuilder(column: $table.osmId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get openingHours => $composableBuilder(
    column: $table.openingHours,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$CachedPlacesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedPlacesTableTable,
          CachedPlaceRow,
          $$CachedPlacesTableTableFilterComposer,
          $$CachedPlacesTableTableOrderingComposer,
          $$CachedPlacesTableTableAnnotationComposer,
          $$CachedPlacesTableTableCreateCompanionBuilder,
          $$CachedPlacesTableTableUpdateCompanionBuilder,
          (
            CachedPlaceRow,
            BaseReferences<
              _$AppDatabase,
              $CachedPlacesTableTable,
              CachedPlaceRow
            >,
          ),
          CachedPlaceRow,
          PrefetchHooks Function()
        > {
  $$CachedPlacesTableTableTableManager(
    _$AppDatabase db,
    $CachedPlacesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedPlacesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedPlacesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedPlacesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> osmId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lng = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> openingHours = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedPlacesTableCompanion(
                osmId: osmId,
                type: type,
                name: name,
                lat: lat,
                lng: lng,
                address: address,
                openingHours: openingHours,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String osmId,
                required String type,
                required String name,
                required double lat,
                required double lng,
                Value<String?> address = const Value.absent(),
                Value<String?> openingHours = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedPlacesTableCompanion.insert(
                osmId: osmId,
                type: type,
                name: name,
                lat: lat,
                lng: lng,
                address: address,
                openingHours: openingHours,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedPlacesTableTable, CachedPlaceRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedPlacesTableTable,
                    CachedPlaceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedPlacesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedPlacesTableTable,
      CachedPlaceRow,
      $$CachedPlacesTableTableFilterComposer,
      $$CachedPlacesTableTableOrderingComposer,
      $$CachedPlacesTableTableAnnotationComposer,
      $$CachedPlacesTableTableCreateCompanionBuilder,
      $$CachedPlacesTableTableUpdateCompanionBuilder,
      (
        CachedPlaceRow,
        BaseReferences<_$AppDatabase, $CachedPlacesTableTable, CachedPlaceRow>,
      ),
      CachedPlaceRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserSettingsTableTableTableManager get userSettingsTable =>
      $$UserSettingsTableTableTableManager(_db, _db.userSettingsTable);
  $$RoutineDefinitionsTableTableTableManager get routineDefinitionsTable =>
      $$RoutineDefinitionsTableTableTableManager(
        _db,
        _db.routineDefinitionsTable,
      );
  $$RoutineLogsTableTableTableManager get routineLogsTable =>
      $$RoutineLogsTableTableTableManager(_db, _db.routineLogsTable);
  $$BookmarksTableTableTableManager get bookmarksTable =>
      $$BookmarksTableTableTableManager(_db, _db.bookmarksTable);
  $$InstalledPacksTableTableTableManager get installedPacksTable =>
      $$InstalledPacksTableTableTableManager(_db, _db.installedPacksTable);
  $$CachedPlacesTableTableTableManager get cachedPlacesTable =>
      $$CachedPlacesTableTableTableManager(_db, _db.cachedPlacesTable);
}
