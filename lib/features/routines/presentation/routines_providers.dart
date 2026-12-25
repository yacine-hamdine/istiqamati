import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/core/database/database_provider.dart';
import 'package:istiqamati/core/providers/app_preferences_provider.dart';
import 'package:istiqamati/features/calendar/data/hijri_calendar_service.dart';
import 'package:istiqamati/features/routines/data/fasting_banner_service.dart';
import 'package:istiqamati/features/routines/data/routines_repository.dart';
import 'package:istiqamati/features/routines/domain/routine_models.dart';
import 'package:istiqamati/features/settings/presentation/user_settings_provider.dart';

final Provider<RoutinesRepository> routinesRepositoryProvider =
    Provider<RoutinesRepository>((ref) {
      return RoutinesRepository(
        db: ref.watch(appDatabaseProvider),
        prefs: ref.watch(sharedPreferencesProvider),
      );
    });

final Provider<FastingBannerService> fastingBannerServiceProvider =
    Provider<FastingBannerService>((ref) => const FastingBannerService());

/// Holds the currently selected day in the weekly strip / heatmap backfill UI.
class SelectedRoutineDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => normalizeRoutineDate(DateTime.now());

  void select(DateTime date) => state = normalizeRoutineDate(date);

  void selectToday() => state = normalizeRoutineDate(DateTime.now());
}

final NotifierProvider<SelectedRoutineDateNotifier, DateTime>
selectedRoutineDateProvider =
    NotifierProvider<SelectedRoutineDateNotifier, DateTime>(
      SelectedRoutineDateNotifier.new,
    );

/// Stores optional per-routine daily reminder times in `SharedPreferences`
/// without triggering Drift instantiations in widget tests.
class RoutineReminderTimesNotifier
    extends Notifier<Map<int, RoutineReminderTime>> {
  static const String _prefKey = 'routine_reminders_v1';

  @override
  Map<int, RoutineReminderTime> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_prefKey);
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

  Future<void> setReminder(int routineId, RoutineReminderTime? time) async {
    final next = Map<int, RoutineReminderTime>.from(state);
    if (time == null) {
      next.remove(routineId);
    } else {
      next[routineId] = time;
    }
    state = next;
    final jsonMap = <String, String>{
      for (final e in next.entries) '${e.key}': e.value.toStorageString(),
    };
    await ref
        .read(sharedPreferencesProvider)
        .setString(_prefKey, jsonEncode(jsonMap));
  }
}

final NotifierProvider<
  RoutineReminderTimesNotifier,
  Map<int, RoutineReminderTime>
>
routineReminderTimesProvider =
    NotifierProvider<
      RoutineReminderTimesNotifier,
      Map<int, RoutineReminderTime>
    >(RoutineReminderTimesNotifier.new);

/// Watches all routine definitions (active + archived), seeding the 11
/// optional Sunnah routines once on first launch.
final StreamProvider<List<RoutineDefinitionRow>> routineDefinitionsProvider =
    StreamProvider<List<RoutineDefinitionRow>>((ref) async* {
      final repo = ref.watch(routinesRepositoryProvider);
      await repo.ensureDefaultSunnahRoutinesSeeded();
      yield* repo.watchAllDefinitions();
    });

/// Watches completion logs across the last 28 days (for heatmap + weekly strip).
final StreamProvider<List<RoutineLogRow>> routineLogsLast28DaysProvider =
    StreamProvider<List<RoutineLogRow>>((ref) {
      final repo = ref.watch(routinesRepositoryProvider);
      final today = normalizeRoutineDate(DateTime.now());
      final start = DateTime(today.year, today.month, today.day - 27);
      return repo.watchLogsInDateRange(
        formatRoutineDateKey(start),
        formatRoutineDateKey(today),
      );
    });

/// Watches completion logs for the currently selected date (supports
/// backfilling any earlier week beyond the 28-day window cleanly).
final StreamProvider<List<RoutineLogRow>> selectedDateLogsProvider =
    StreamProvider<List<RoutineLogRow>>((ref) {
      final selectedDate = ref.watch(selectedRoutineDateProvider);
      final today = normalizeRoutineDate(DateTime.now());
      final windowStart = DateTime(today.year, today.month, today.day - 27);
      final selectedKey = formatRoutineDateKey(selectedDate);

      if (!selectedDate.isBefore(windowStart) && !selectedDate.isAfter(today)) {
        final logs =
            ref.watch(routineLogsLast28DaysProvider).value ??
            const <RoutineLogRow>[];
        return Stream<List<RoutineLogRow>>.value(
          logs.where((l) => l.dateKey == selectedKey).toList(growable: false),
        );
      }

      return ref
          .watch(routinesRepositoryProvider)
          .watchLogsInDateRange(selectedKey, selectedKey);
    });

/// Pure local analytics derivation for the 28-day emerald consistency heatmap
/// and gentle non-punitive rhythm streak.
final Provider<RoutineAnalyticsSummary> routineAnalyticsProvider =
    Provider<RoutineAnalyticsSummary>((ref) {
      final defs =
          ref.watch(routineDefinitionsProvider).value ??
          const <RoutineDefinitionRow>[];
      final logs =
          ref.watch(routineLogsLast28DaysProvider).value ??
          const <RoutineLogRow>[];
      final hijriOffset = ref.watch(userSettingsProvider).value?.hijriOffset ?? 0;

      final activeDefs = defs
          .where((d) => !d.isArchived)
          .toList(growable: false);
      if (activeDefs.isEmpty) {
        return FastingBannerService.computeAnalytics(
          today: DateTime.now(),
          activeDefinitions: const <RoutineDefinitionRow>[],
          logsLast28Days: logs,
          hijriService: const HijriCalendarService(),
          hijriOffset: hijriOffset,
        );
      }

      return FastingBannerService.computeAnalytics(
        today: DateTime.now(),
        activeDefinitions: activeDefs,
        logsLast28Days: logs,
        hijriService: const HijriCalendarService(),
        hijriOffset: hijriOffset,
      );
    });

/// Contextual Sunnah fasting reminder banner for the selected date, strictly
/// respecting the user's `±2` day lunar sighting offset.
final Provider<FastingBannerContext> fastingBannerContextProvider =
    Provider<FastingBannerContext>((ref) {
      final selectedDate = ref.watch(selectedRoutineDateProvider);
      final hijriOffset = ref.watch(userSettingsProvider).value?.hijriOffset ?? 0;
      return ref
          .watch(fastingBannerServiceProvider)
          .evaluate(date: selectedDate, hijriOffset: hijriOffset);
    });
