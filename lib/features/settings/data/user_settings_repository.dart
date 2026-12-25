import 'package:drift/drift.dart';

import 'package:istiqamati/core/database/app_database.dart';

/// Repository managing the singleton `user_settings` row (`id = 1`) in Drift.
class UserSettingsRepository {
  UserSettingsRepository(this._db);

  final AppDatabase _db;

  /// Ensures the default singleton settings row exists.
  Future<void> ensureDefaultRow() async {
    await _db
        .into(_db.userSettingsTable)
        .insert(
          const UserSettingsTableCompanion(id: Value<int>(1)),
          mode: InsertMode.insertOrIgnore,
        );
  }

  /// Watches the singleton settings row, emitting a default row if missing.
  Stream<UserSettingsRow> watchSettings() {
    return (_db.select(_db.userSettingsTable)..where((t) => t.id.equals(1)))
        .watchSingleOrNull()
        .asyncMap((row) async {
          if (row != null) return row;
          await ensureDefaultRow();
          return getSettings();
        });
  }

  /// Reads the current settings row, creating the default row if needed.
  Future<UserSettingsRow> getSettings() async {
    final row = await (_db.select(
      _db.userSettingsTable,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
    if (row != null) return row;
    await ensureDefaultRow();
    return (_db.select(
      _db.userSettingsTable,
    )..where((t) => t.id.equals(1))).getSingle();
  }

  Future<void> updateLocation({
    required double latitude,
    required double longitude,
    required String cityName,
  }) {
    return _update(
      UserSettingsTableCompanion(
        latitude: Value<double?>(latitude),
        longitude: Value<double?>(longitude),
        cityName: Value<String?>(cityName),
        updatedAt: Value<DateTime>(DateTime.now()),
      ),
    );
  }

  Future<void> updateCalculationMethod(
    String method, {
    double? customFajrAngle,
    double? customIshaAngle,
  }) {
    return _update(
      UserSettingsTableCompanion(
        calculationMethod: Value<String>(method),
        customFajrAngle: customFajrAngle != null
            ? Value<double?>(customFajrAngle)
            : const Value<double?>.absent(),
        customIshaAngle: customIshaAngle != null
            ? Value<double?>(customIshaAngle)
            : const Value<double?>.absent(),
        updatedAt: Value<DateTime>(DateTime.now()),
      ),
    );
  }

  Future<void> updateMadhab(String madhab) {
    return _update(
      UserSettingsTableCompanion(
        madhab: Value<String>(madhab),
        updatedAt: Value<DateTime>(DateTime.now()),
      ),
    );
  }

  Future<void> updateHijriOffset(int offset) {
    final clamped = offset.clamp(-2, 2);
    return _update(
      UserSettingsTableCompanion(
        hijriOffset: Value<int>(clamped),
        updatedAt: Value<DateTime>(DateTime.now()),
      ),
    );
  }

  Future<void> updatePreferredQuranScript(String script) {
    return _update(
      UserSettingsTableCompanion(
        preferredQuranScript: Value<String>(script),
        updatedAt: Value<DateTime>(DateTime.now()),
      ),
    );
  }

  Future<void> updateLocale(String locale) {
    return _update(
      UserSettingsTableCompanion(
        locale: Value<String>(locale),
        updatedAt: Value<DateTime>(DateTime.now()),
      ),
    );
  }

  Future<void> updatePrayerReminder({
    required String prayerKey,
    required bool enabled,
  }) {
    final now = Value<DateTime>(DateTime.now());
    final companion = switch (prayerKey) {
      'fajr' => UserSettingsTableCompanion(
        fajrReminder: Value<bool>(enabled),
        updatedAt: now,
      ),
      'dhuhr' => UserSettingsTableCompanion(
        dhuhrReminder: Value<bool>(enabled),
        updatedAt: now,
      ),
      'asr' => UserSettingsTableCompanion(
        asrReminder: Value<bool>(enabled),
        updatedAt: now,
      ),
      'maghrib' => UserSettingsTableCompanion(
        maghribReminder: Value<bool>(enabled),
        updatedAt: now,
      ),
      'isha' => UserSettingsTableCompanion(
        ishaReminder: Value<bool>(enabled),
        updatedAt: now,
      ),
      _ => null,
    };
    if (companion == null) return Future<void>.value();
    return _update(companion);
  }

  Future<void> updateAdhkarReminders({
    bool? morning,
    bool? evening,
    bool? fasting,
  }) {
    return _update(
      UserSettingsTableCompanion(
        adhkarMorningReminder: morning != null
            ? Value<bool>(morning)
            : const Value<bool>.absent(),
        adhkarEveningReminder: evening != null
            ? Value<bool>(evening)
            : const Value<bool>.absent(),
        fastingReminder: fasting != null
            ? Value<bool>(fasting)
            : const Value<bool>.absent(),
        updatedAt: Value<DateTime>(DateTime.now()),
      ),
    );
  }

  Future<void> _update(UserSettingsTableCompanion companion) async {
    await ensureDefaultRow();
    await (_db.update(
      _db.userSettingsTable,
    )..where((t) => t.id.equals(1))).write(companion);
  }
}
