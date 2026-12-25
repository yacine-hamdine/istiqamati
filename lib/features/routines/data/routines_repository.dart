import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/features/routines/data/default_sunnah_routines.dart';
import 'package:istiqamati/features/routines/domain/routine_models.dart';

/// Local-first Drift repository for Istiqama routines, daily logs, and
/// optional per-routine reminder times stored in `SharedPreferences`.
class RoutinesRepository {
  RoutinesRepository({
    required this._db,
    required this._prefs,
  });

  static const String _seededPrefKey = 'routines_sunnah_seeded_v1';
  static const String _remindersPrefKey = 'routine_reminders_v1';

  final AppDatabase _db;
  final SharedPreferences _prefs;

  /// Seeds all 11 optional built-in Sunnah routines once on first launch,
  /// safely preserving any existing rows (such as Home starter seeds).
  Future<void> ensureDefaultSunnahRoutinesSeeded() async {
    if (_prefs.getBool(_seededPrefKey) == true) return;

    await _db.batch((batch) {
      for (final spec in kDefaultSunnahRoutines) {
        batch.insert(
          _db.routineDefinitionsTable,
          RoutineDefinitionsTableCompanion(
            key: Value<String?>(spec.key),
            title: Value<String>(spec.defaultTitle),
            category: Value<String>(spec.category.dbValue),
            scheduleType: Value<String>(spec.scheduleType.dbValue),
            targetCount: Value<int>(spec.targetCount),
            sortOrder: Value<int>(spec.sortOrder),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });

    await _prefs.setBool(_seededPrefKey, true);
  }

  /// Watches all routine definitions (active and archived) ordered by
  /// `sortOrder`, then `id`.
  Stream<List<RoutineDefinitionRow>> watchAllDefinitions() {
    return (_db.select(_db.routineDefinitionsTable)
          ..orderBy(<OrderingTerm Function($RoutineDefinitionsTableTable)>[
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .watch();
  }

  /// Watches completion logs inclusively between [startDateKey] and
  /// [endDateKey] (`YYYY-MM-DD`).
  Stream<List<RoutineLogRow>> watchLogsInDateRange(
    String startDateKey,
    String endDateKey,
  ) {
    return (_db.select(_db.routineLogsTable)..where(
          (t) =>
              t.dateKey.isBiggerOrEqualValue(startDateKey) &
              t.dateKey.isSmallerOrEqualValue(endDateKey),
        ))
        .watch();
  }

  /// Upserts a completion count (clamped `>= 0`) for [routineId] on [dateKey].
  Future<void> setCompletedCount({
    required int routineId,
    required String dateKey,
    required int count,
  }) async {
    final safeCount = count < 0 ? 0 : count;
    final existing =
        await (_db.select(_db.routineLogsTable)..where(
              (t) =>
                  t.routineId.equals(routineId) & t.dateKey.equals(dateKey),
            ))
            .getSingleOrNull();

    if (existing != null) {
      await (_db.update(
        _db.routineLogsTable,
      )..where((t) => t.id.equals(existing.id))).write(
        RoutineLogsTableCompanion(
          completedCount: Value<int>(safeCount),
          updatedAt: Value<DateTime>(DateTime.now()),
        ),
      );
    } else {
      await _db.into(_db.routineLogsTable).insert(
        RoutineLogsTableCompanion(
          routineId: Value<int>(routineId),
          dateKey: Value<String>(dateKey),
          completedCount: Value<int>(safeCount),
          updatedAt: Value<DateTime>(DateTime.now()),
        ),
      );
    }
  }

  /// Creates a new custom user routine and returns its inserted row ID.
  Future<int> createCustomRoutine({
    required String title,
    required RoutineCategory category,
    required RoutineScheduleType scheduleType,
    required int targetCount,
  }) async {
    final existing = await _db.select(_db.routineDefinitionsTable).get();
    final nextOrder = existing.isEmpty
        ? 0
        : existing
                  .map((e) => e.sortOrder)
                  .reduce((a, b) => a > b ? a : b) +
              1;

    return _db.into(_db.routineDefinitionsTable).insert(
      RoutineDefinitionsTableCompanion.insert(
        title: title.trim(),
        category: category.dbValue,
        scheduleType: Value<String>(scheduleType.dbValue),
        targetCount: Value<int>(targetCount < 1 ? 1 : targetCount),
        sortOrder: Value<int>(nextOrder),
      ),
    );
  }

  /// Updates an existing routine definition (built-in or custom).
  Future<void> updateRoutine({
    required int id,
    required String title,
    required RoutineCategory category,
    required RoutineScheduleType scheduleType,
    required int targetCount,
    required bool isArchived,
  }) async {
    await (_db.update(
      _db.routineDefinitionsTable,
    )..where((t) => t.id.equals(id))).write(
      RoutineDefinitionsTableCompanion(
        title: Value<String>(title.trim()),
        category: Value<String>(category.dbValue),
        scheduleType: Value<String>(scheduleType.dbValue),
        targetCount: Value<int>(targetCount < 1 ? 1 : targetCount),
        isArchived: Value<bool>(isArchived),
      ),
    );
  }

  /// Hides or re-enables a routine without losing historical logs.
  Future<void> setArchived(int id, {required bool archived}) async {
    await (_db.update(
      _db.routineDefinitionsTable,
    )..where((t) => t.id.equals(id))).write(
      RoutineDefinitionsTableCompanion(
        isArchived: Value<bool>(archived),
      ),
    );
  }

  /// Permanently deletes a routine (and cascades logs) plus clears its reminder.
  Future<void> deleteRoutine(int id) async {
    await (_db.delete(
      _db.routineDefinitionsTable,
    )..where((t) => t.id.equals(id))).go();
    await saveReminderTime(id, null);
  }

  Map<int, RoutineReminderTime> loadReminderTimes() {
    final raw = _prefs.getString(_remindersPrefKey);
    if (raw == null || raw.isEmpty) return const <int, RoutineReminderTime>{};
    try {
      final decoded = jsonDecode(raw) as Map<String, Object?>;
      final map = <int, RoutineReminderTime>{};
      for (final entry in decoded.entries) {
        final id = int.tryParse(entry.key);
        final parsed = RoutineReminderTime.tryParse(entry.value?.toString());
        if (id != null && parsed != null) {
          map[id] = parsed;
        }
      }
      return map;
    } catch (_) {
      return const <int, RoutineReminderTime>{};
    }
  }

  Future<void> saveReminderTime(
    int routineId,
    RoutineReminderTime? time,
  ) async {
    final map = Map<int, RoutineReminderTime>.from(loadReminderTimes());
    if (time == null) {
      map.remove(routineId);
    } else {
      map[routineId] = time;
    }
    final jsonMap = <String, String>{
      for (final e in map.entries) '${e.key}': e.value.toStorageString(),
    };
    await _prefs.setString(_remindersPrefKey, jsonEncode(jsonMap));
  }
}
