import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/core/providers/app_preferences_provider.dart';

const int kBackupSchemaVersion = 1;
const String kBackupAppId = 'istiqamati';

/// Thrown when an imported JSON file fails schema or integrity validation.
class BackupValidationException implements Exception {
  const BackupValidationException(this.message);
  final String message;

  @override
  String toString() => 'BackupValidationException: $message';
}

/// Strategy used when restoring a [BackupSnapshot] into the local database.
enum BackupImportMode { merge, replace }

/// Summary returned after restoring a backup snapshot.
class BackupRestoreReport {
  const BackupRestoreReport({
    required this.routinesRestored,
    required this.logsRestored,
    required this.bookmarksRestored,
    required this.missingPackIds,
  });

  final int routinesRestored;
  final int logsRestored;
  final int bookmarksRestored;

  /// Pack IDs referenced by the backup that are not currently installed on
  /// this device, enabling one-tap re-download from Pack Manager.
  final List<String> missingPackIds;
}

/// Versioned, portable snapshot of personal user data. Never embeds large
/// Quran or Hadith `.sqlite` packs — stores `installedPackIds` only.
class BackupSnapshot {
  const BackupSnapshot({
    required this.schemaVersion,
    required this.app,
    required this.exportedAt,
    required this.userSettings,
    required this.routineDefinitions,
    required this.routineLogs,
    required this.bookmarks,
    required this.installedPackIds,
    this.routineReminders = const <String, String>{},
  });

  final int schemaVersion;
  final String app;
  final DateTime exportedAt;
  final Map<String, Object?> userSettings;
  final List<Map<String, Object?>> routineDefinitions;
  final List<Map<String, Object?>> routineLogs;
  final List<Map<String, Object?>> bookmarks;
  final List<String> installedPackIds;
  final Map<String, String> routineReminders;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'schemaVersion': schemaVersion,
      'app': app,
      'exportedAt': exportedAt.toUtc().toIso8601String(),
      'userSettings': userSettings,
      'routineDefinitions': routineDefinitions,
      'routineLogs': routineLogs,
      'bookmarks': bookmarks,
      'installedPackIds': installedPackIds,
      'routineReminders': routineReminders,
    };
  }

  String toJsonString({bool pretty = true}) {
    final encoder = pretty
        ? const JsonEncoder.withIndent('  ')
        : const JsonEncoder();
    return encoder.convert(toJson());
  }

  /// Parses and strictly validates a raw JSON backup payload.
  static BackupSnapshot fromJsonString(String rawJson) {
    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException {
      throw const BackupValidationException('Malformed JSON payload');
    }

    if (decoded is! Map) {
      throw const BackupValidationException('Backup root must be a JSON object');
    }
    final root = Map<String, Object?>.from(decoded);

    final app = root['app'];
    if (app != kBackupAppId) {
      throw const BackupValidationException('Invalid backup app identifier');
    }

    final rawVersion = root['schemaVersion'];
    if (rawVersion is! int ||
        rawVersion < 1 ||
        rawVersion > kBackupSchemaVersion) {
      throw BackupValidationException(
        'Unsupported backup schemaVersion: $rawVersion',
      );
    }

    final rawExportedAt = root['exportedAt'];
    final exportedAt = rawExportedAt is String
        ? (DateTime.tryParse(rawExportedAt) ??
              (throw const BackupValidationException('Invalid exportedAt')))
        : throw const BackupValidationException('Missing exportedAt timestamp');

    final userSettings = _requireMap(root['userSettings'], 'userSettings');
    final routineDefinitions = _requireListOfMaps(
      root['routineDefinitions'],
      'routineDefinitions',
    );
    final routineLogs = _requireListOfMaps(root['routineLogs'], 'routineLogs');
    final bookmarks = _requireListOfMaps(root['bookmarks'], 'bookmarks');

    final rawPackIds = root['installedPackIds'];
    if (rawPackIds is! List) {
      throw const BackupValidationException('installedPackIds must be a list');
    }
    final installedPackIds = rawPackIds.map((e) => e.toString()).toList();

    final reminders = <String, String>{};
    final rawReminders = root['routineReminders'];
    if (rawReminders is Map) {
      for (final entry in rawReminders.entries) {
        if (entry.value != null) {
          reminders[entry.key.toString()] = entry.value.toString();
        }
      }
    }

    return BackupSnapshot(
      schemaVersion: rawVersion,
      app: kBackupAppId,
      exportedAt: exportedAt,
      userSettings: userSettings,
      routineDefinitions: routineDefinitions,
      routineLogs: routineLogs,
      bookmarks: bookmarks,
      installedPackIds: installedPackIds,
      routineReminders: reminders,
    );
  }

  static Map<String, Object?> _requireMap(Object? value, String field) {
    if (value is! Map) {
      throw BackupValidationException('$field must be an object');
    }
    return Map<String, Object?>.from(value);
  }

  static List<Map<String, Object?>> _requireListOfMaps(
    Object? value,
    String field,
  ) {
    if (value is! List) {
      throw BackupValidationException('$field must be a list');
    }
    final result = <Map<String, Object?>>[];
    for (final item in value) {
      if (item is! Map) {
        throw BackupValidationException('$field entries must be objects');
      }
      result.add(Map<String, Object?>.from(item));
    }
    return result;
  }
}

/// Exports and atomically restores personal Drift tables into/from a versioned
/// [BackupSnapshot].
class BackupSerializer {
  BackupSerializer({
    required this._db,
    required this._prefs,
  });

  static const String _routineRemindersPrefKey = 'routine_reminders_v1';

  final AppDatabase _db;
  final SharedPreferences _prefs;

  Future<BackupSnapshot> exportSnapshot() async {
    final settingsRow = await (_db.select(
      _db.userSettingsTable,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
    final routines = await _db.select(_db.routineDefinitionsTable).get();
    final logs = await _db.select(_db.routineLogsTable).get();
    final bookmarks = await _db.select(_db.bookmarksTable).get();
    final installedPacks = await _db.select(_db.installedPacksTable).get();

    final routineById = <int, RoutineDefinitionRow>{
      for (final r in routines) r.id: r,
    };

    final rawReminders = _prefs.getString(_routineRemindersPrefKey);
    final remindersByStableRef = <String, String>{};
    if (rawReminders != null && rawReminders.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawReminders) as Map<String, Object?>;
        for (final e in decoded.entries) {
          final id = int.tryParse(e.key);
          final def = id != null ? routineById[id] : null;
          if (def != null && e.value != null) {
            final stableRef = _stableRoutineRef(def.key, def.title, def.category);
            remindersByStableRef[stableRef] = e.value.toString();
          }
        }
      } catch (_) {}
    }

    final settingsJson = settingsRow == null
        ? <String, Object?>{
            'locale': _prefs.getString(AppPreferencesKeys.localeCode) ?? 'en',
            'themeMode':
                _prefs.getString(AppPreferencesKeys.themeMode) ?? 'system',
          }
        : <String, Object?>{
            'calculationMethod': settingsRow.calculationMethod,
            'madhab': settingsRow.madhab,
            'customFajrAngle': settingsRow.customFajrAngle,
            'customIshaAngle': settingsRow.customIshaAngle,
            'hijriOffset': settingsRow.hijriOffset,
            'preferredQuranScript': settingsRow.preferredQuranScript,
            'translationLang': settingsRow.translationLang,
            'latitude': settingsRow.latitude,
            'longitude': settingsRow.longitude,
            'cityName': settingsRow.cityName,
            'themeMode':
                _prefs.getString(AppPreferencesKeys.themeMode) ??
                settingsRow.themeMode,
            'locale':
                _prefs.getString(AppPreferencesKeys.localeCode) ??
                settingsRow.locale,
            'fajrReminder': settingsRow.fajrReminder,
            'dhuhrReminder': settingsRow.dhuhrReminder,
            'asrReminder': settingsRow.asrReminder,
            'maghribReminder': settingsRow.maghribReminder,
            'ishaReminder': settingsRow.ishaReminder,
            'adhkarMorningReminder': settingsRow.adhkarMorningReminder,
            'adhkarEveningReminder': settingsRow.adhkarEveningReminder,
            'fastingReminder': settingsRow.fastingReminder,
          };

    return BackupSnapshot(
      schemaVersion: kBackupSchemaVersion,
      app: kBackupAppId,
      exportedAt: DateTime.now().toUtc(),
      userSettings: settingsJson,
      routineDefinitions: routines
          .map(
            (r) => <String, Object?>{
              'key': r.key,
              'title': r.title,
              'category': r.category,
              'scheduleType': r.scheduleType,
              'targetCount': r.targetCount,
              'isArchived': r.isArchived,
              'sortOrder': r.sortOrder,
              'createdAt': r.createdAt.toUtc().toIso8601String(),
            },
          )
          .toList(growable: false),
      routineLogs: logs
          .map((l) {
            final def = routineById[l.routineId];
            return <String, Object?>{
              'routineRef': def != null
                  ? _stableRoutineRef(def.key, def.title, def.category)
                  : null,
              'routineKey': def?.key,
              'routineTitle': def?.title,
              'dateKey': l.dateKey,
              'completedCount': l.completedCount,
              'note': l.note,
              'updatedAt': l.updatedAt.toUtc().toIso8601String(),
            };
          })
          .toList(growable: false),
      bookmarks: bookmarks
          .map(
            (b) => <String, Object?>{
              'type': b.type,
              'refKey': b.refKey,
              'label': b.label,
              'note': b.note,
              'createdAt': b.createdAt.toUtc().toIso8601String(),
            },
          )
          .toList(growable: false),
      installedPackIds: installedPacks
          .map((p) => p.packId)
          .toList(growable: false),
      routineReminders: remindersByStableRef,
    );
  }

  Future<BackupRestoreReport> restoreSnapshot(
    BackupSnapshot snapshot, {
    required BackupImportMode mode,
  }) async {
    var routinesCount = 0;
    var logsCount = 0;
    var bookmarksCount = 0;
    final remappedReminders = <String, String>{};

    await _db.transaction(() async {
      // 1. User settings (singleton row id = 1)
      final s = snapshot.userSettings;
      await _db
          .into(_db.userSettingsTable)
          .insert(
            const UserSettingsTableCompanion(id: Value<int>(1)),
            mode: InsertMode.insertOrIgnore,
          );
      await (_db.update(
        _db.userSettingsTable,
      )..where((t) => t.id.equals(1))).write(
        UserSettingsTableCompanion(
          calculationMethod: s['calculationMethod'] is String
              ? Value<String>(s['calculationMethod']! as String)
              : const Value<String>.absent(),
          madhab: s['madhab'] is String
              ? Value<String>(s['madhab']! as String)
              : const Value<String>.absent(),
          customFajrAngle: s.containsKey('customFajrAngle')
              ? Value<double?>(_asDouble(s['customFajrAngle']))
              : const Value<double?>.absent(),
          customIshaAngle: s.containsKey('customIshaAngle')
              ? Value<double?>(_asDouble(s['customIshaAngle']))
              : const Value<double?>.absent(),
          hijriOffset: s['hijriOffset'] is num
              ? Value<int>((s['hijriOffset']! as num).toInt().clamp(-2, 2))
              : const Value<int>.absent(),
          preferredQuranScript: s['preferredQuranScript'] is String
              ? Value<String>(s['preferredQuranScript']! as String)
              : const Value<String>.absent(),
          translationLang: s['translationLang'] is String
              ? Value<String>(s['translationLang']! as String)
              : const Value<String>.absent(),
          latitude: s.containsKey('latitude')
              ? Value<double?>(_asDouble(s['latitude']))
              : const Value<double?>.absent(),
          longitude: s.containsKey('longitude')
              ? Value<double?>(_asDouble(s['longitude']))
              : const Value<double?>.absent(),
          cityName: s.containsKey('cityName')
              ? Value<String?>(s['cityName']?.toString())
              : const Value<String?>.absent(),
          themeMode: s['themeMode'] is String
              ? Value<String>(s['themeMode']! as String)
              : const Value<String>.absent(),
          locale: s['locale'] is String
              ? Value<String>(s['locale']! as String)
              : const Value<String>.absent(),
          fajrReminder: s['fajrReminder'] is bool
              ? Value<bool>(s['fajrReminder']! as bool)
              : const Value<bool>.absent(),
          dhuhrReminder: s['dhuhrReminder'] is bool
              ? Value<bool>(s['dhuhrReminder']! as bool)
              : const Value<bool>.absent(),
          asrReminder: s['asrReminder'] is bool
              ? Value<bool>(s['asrReminder']! as bool)
              : const Value<bool>.absent(),
          maghribReminder: s['maghribReminder'] is bool
              ? Value<bool>(s['maghribReminder']! as bool)
              : const Value<bool>.absent(),
          ishaReminder: s['ishaReminder'] is bool
              ? Value<bool>(s['ishaReminder']! as bool)
              : const Value<bool>.absent(),
          adhkarMorningReminder: s['adhkarMorningReminder'] is bool
              ? Value<bool>(s['adhkarMorningReminder']! as bool)
              : const Value<bool>.absent(),
          adhkarEveningReminder: s['adhkarEveningReminder'] is bool
              ? Value<bool>(s['adhkarEveningReminder']! as bool)
              : const Value<bool>.absent(),
          fastingReminder: s['fastingReminder'] is bool
              ? Value<bool>(s['fastingReminder']! as bool)
              : const Value<bool>.absent(),
          updatedAt: Value<DateTime>(DateTime.now()),
        ),
      );

      // 2. Replace clears personal tables first
      if (mode == BackupImportMode.replace) {
        await _db.delete(_db.routineLogsTable).go();
        await _db.delete(_db.routineDefinitionsTable).go();
        await _db.delete(_db.bookmarksTable).go();
      }

      // 3. Routine definitions & build stable-ref -> row-id map
      final existingDefs = await _db.select(_db.routineDefinitionsTable).get();
      final idByStableRef = <String, int>{
        for (final def in existingDefs)
          _stableRoutineRef(def.key, def.title, def.category): def.id,
      };
      final idByKey = <String, int>{
        for (final def in existingDefs)
          if (def.key != null) def.key!: def.id,
      };

      for (final raw in snapshot.routineDefinitions) {
        final key = raw['key']?.toString();
        final title = (raw['title'] ?? '').toString().trim();
        if (title.isEmpty) continue;
        final category = (raw['category'] ?? 'custom').toString();
        final scheduleType = (raw['scheduleType'] ?? 'daily').toString();
        final targetCount = (_asInt(raw['targetCount']) ?? 1).clamp(1, 500);
        final isArchived = raw['isArchived'] is bool
            ? raw['isArchived']! as bool
            : false;
        final sortOrder = _asInt(raw['sortOrder']) ?? 0;
        final stableRef = _stableRoutineRef(key, title, category);

        final existingId = (key != null ? idByKey[key] : null) ??
            idByStableRef[stableRef];

        if (existingId != null) {
          await (_db.update(
            _db.routineDefinitionsTable,
          )..where((t) => t.id.equals(existingId))).write(
            RoutineDefinitionsTableCompanion(
              title: Value<String>(title),
              category: Value<String>(category),
              scheduleType: Value<String>(scheduleType),
              targetCount: Value<int>(targetCount),
              isArchived: Value<bool>(isArchived),
              sortOrder: Value<int>(sortOrder),
            ),
          );
          idByStableRef[stableRef] = existingId;
        } else {
          final insertedId = await _db
              .into(_db.routineDefinitionsTable)
              .insert(
                RoutineDefinitionsTableCompanion.insert(
                  key: Value<String?>(key),
                  title: title,
                  category: category,
                  scheduleType: Value<String>(scheduleType),
                  targetCount: Value<int>(targetCount),
                  isArchived: Value<bool>(isArchived),
                  sortOrder: Value<int>(sortOrder),
                ),
              );
          idByStableRef[stableRef] = insertedId;
          if (key != null) idByKey[key] = insertedId;
        }
        routinesCount++;
      }

      // 4. Routine logs
      for (final raw in snapshot.routineLogs) {
        final dateKey = raw['dateKey']?.toString();
        if (dateKey == null || dateKey.isEmpty) continue;
        final ref = raw['routineRef']?.toString();
        final key = raw['routineKey']?.toString();
        final routineId =
            (ref != null ? idByStableRef[ref] : null) ??
            (key != null ? idByKey[key] : null);
        if (routineId == null) continue;

        final completedCount = (_asInt(raw['completedCount']) ?? 0).clamp(
          0,
          10000,
        );
        final note = raw['note']?.toString();
        final existingLog =
            await (_db.select(_db.routineLogsTable)..where(
                  (t) =>
                      t.routineId.equals(routineId) & t.dateKey.equals(dateKey),
                ))
                .getSingleOrNull();

        if (existingLog != null) {
          await (_db.update(
            _db.routineLogsTable,
          )..where((t) => t.id.equals(existingLog.id))).write(
            RoutineLogsTableCompanion(
              completedCount: Value<int>(
                mode == BackupImportMode.merge
                    ? (completedCount > existingLog.completedCount
                          ? completedCount
                          : existingLog.completedCount)
                    : completedCount,
              ),
              note: Value<String?>(note ?? existingLog.note),
              updatedAt: Value<DateTime>(DateTime.now()),
            ),
          );
        } else {
          await _db
              .into(_db.routineLogsTable)
              .insert(
                RoutineLogsTableCompanion.insert(
                  routineId: routineId,
                  dateKey: dateKey,
                  completedCount: Value<int>(completedCount),
                  note: Value<String?>(note),
                ),
              );
        }
        logsCount++;
      }

      // 5. Bookmarks
      for (final raw in snapshot.bookmarks) {
        final type = raw['type']?.toString();
        final refKey = raw['refKey']?.toString();
        final label = raw['label']?.toString();
        if (type == null || refKey == null || label == null) continue;

        await _db
            .into(_db.bookmarksTable)
            .insert(
              BookmarksTableCompanion.insert(
                type: type,
                refKey: refKey,
                label: label,
                note: Value<String?>(raw['note']?.toString()),
              ),
              mode: InsertMode.insertOrReplace,
            );
        bookmarksCount++;
      }

      // 6. Remap routine reminders by stable ref -> local row id
      for (final entry in snapshot.routineReminders.entries) {
        final id = idByStableRef[entry.key];
        if (id != null) {
          remappedReminders['$id'] = entry.value;
        }
      }
    });

    // Sync locale & theme preferences into SharedPreferences
    final locale = snapshot.userSettings['locale'];
    if (locale is String &&
        const <String>{'ar', 'fr', 'en'}.contains(locale)) {
      await _prefs.setString(AppPreferencesKeys.localeCode, locale);
    }
    final themeMode = snapshot.userSettings['themeMode'];
    if (themeMode is String &&
        const <String>{'system', 'light', 'dark'}.contains(themeMode)) {
      await _prefs.setString(AppPreferencesKeys.themeMode, themeMode);
    }
    if (remappedReminders.isNotEmpty || mode == BackupImportMode.replace) {
      await _prefs.setString(
        _routineRemindersPrefKey,
        jsonEncode(remappedReminders),
      );
    }

    // Check which pack IDs from backup are missing on this device
    final installedRows = await _db.select(_db.installedPacksTable).get();
    final installedSet = installedRows.map((p) => p.packId).toSet();
    final missingPacks = snapshot.installedPackIds
        .where((id) => !installedSet.contains(id))
        .toList(growable: false);

    return BackupRestoreReport(
      routinesRestored: routinesCount,
      logsRestored: logsCount,
      bookmarksRestored: bookmarksCount,
      missingPackIds: missingPacks,
    );
  }

  static String _stableRoutineRef(String? key, String title, String category) {
    if (key != null && key.trim().isNotEmpty) return 'key:$key';
    return 'custom:${category.toLowerCase()}:${title.trim().toLowerCase()}';
  }

  static double? _asDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static int? _asInt(Object? value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
