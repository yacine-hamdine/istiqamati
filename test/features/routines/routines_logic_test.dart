import 'package:flutter_test/flutter_test.dart';

import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/features/calendar/data/hijri_calendar_service.dart';
import 'package:istiqamati/features/routines/data/default_sunnah_routines.dart';
import 'package:istiqamati/features/routines/data/fasting_banner_service.dart';
import 'package:istiqamati/features/routines/domain/routine_models.dart';

void main() {
  const hijriService = HijriCalendarService();
  const bannerService = FastingBannerService(hijriService: hijriService);

  group('Default Sunnah routines catalog', () {
    test('seeds all 11 optional built-in routines with unique keys', () {
      expect(kDefaultSunnahRoutines.length, 11);
      final keys = kDefaultSunnahRoutines.map((e) => e.key).toSet();
      expect(keys.length, 11);

      final byKey = <String, DefaultSunnahRoutineSpec>{
        for (final spec in kDefaultSunnahRoutines) spec.key: spec,
      };
      expect(byKey['rawatib']?.targetCount, 12);
      expect(byKey['quran_wird']?.targetCount, 4);
      expect(
        byKey['mon_thu_fast']?.scheduleType,
        RoutineScheduleType.monThu,
      );
      expect(
        byKey['white_days_fast']?.scheduleType,
        RoutineScheduleType.hijriWhiteDays,
      );
    });
  });

  group('FastingBannerService.evaluate', () {
    test('detects White Days (13-15 Hijri) and respects ±2 day offset', () {
      // Find a Gregorian date corresponding to 13th of a Hijri month (offset 0)
      final greg13 = hijriService.toGregorian(1448, 7, 13, offsetDays: 0);
      final ctxExact = bannerService.evaluate(date: greg13, hijriOffset: 0);
      expect(ctxExact.kind, FastingBannerKind.whiteDaysOngoing);
      expect(ctxExact.hijriDay, 13);

      // Day before (12th Hijri) -> White Days begin in 1 day
      final greg12 = greg13.subtract(const Duration(days: 1));
      final ctxEve = bannerService.evaluate(date: greg12, hijriOffset: 0);
      expect(ctxEve.kind, FastingBannerKind.whiteDaysSoon);
      expect(ctxEve.daysUntil, 1);

      // Shifting offset by +1 makes greg12 appear as Hijri day 13 (ongoing)
      final ctxShifted = bannerService.evaluate(date: greg12, hijriOffset: 1);
      expect(ctxShifted.kind, FastingBannerKind.whiteDaysOngoing);
      expect(ctxShifted.hijriDay, 13);
    });

    test('surfaces tomorrow Monday and tomorrow Thursday reminders', () {
      // Pick dates outside White Days (day 2–8 of a Hijri month)
      final start = hijriService.toGregorian(1448, 7, 2, offsetDays: 0);
      DateTime? sunday;
      DateTime? wednesday;
      for (var i = 0; i < 7; i++) {
        final d = start.add(Duration(days: i));
        if (d.weekday == DateTime.sunday) sunday = d;
        if (d.weekday == DateTime.wednesday) wednesday = d;
      }
      expect(sunday, isNotNull);
      expect(wednesday, isNotNull);

      final sunCtx = bannerService.evaluate(date: sunday!, hijriOffset: 0);
      expect(sunCtx.kind, FastingBannerKind.tomorrowMonday);
      expect(sunCtx.daysUntil, 1);

      final wedCtx = bannerService.evaluate(date: wednesday!, hijriOffset: 0);
      expect(wedCtx.kind, FastingBannerKind.tomorrowThursday);
      expect(wedCtx.daysUntil, 1);
    });
  });

  group('FastingBannerService.computeAnalytics', () {
    test('builds 28-day heatmap and computes gentle non-punitive rhythm', () {
      final today = DateTime(2026, 12, 25);
      final defs = <RoutineDefinitionRow>[
        RoutineDefinitionRow(
          id: 1,
          key: 'duha',
          title: 'Duha',
          category: 'prayer',
          scheduleType: 'daily',
          targetCount: 1,
          isArchived: false,
          sortOrder: 0,
          createdAt: today,
        ),
        RoutineDefinitionRow(
          id: 2,
          key: 'witr',
          title: 'Witr',
          category: 'prayer',
          scheduleType: 'daily',
          targetCount: 1,
          isArchived: false,
          sortOrder: 1,
          createdAt: today,
        ),
      ];

      // Log yesterday (1/2) and 2 days ago (2/2), leave today unlogged yet.
      // Gentle streak should preserve 2-day rhythm!
      final d1 = today.subtract(const Duration(days: 1));
      final d2 = today.subtract(const Duration(days: 2));
      final logs = <RoutineLogRow>[
        RoutineLogRow(
          id: 1,
          routineId: 1,
          dateKey: formatRoutineDateKey(d1),
          completedCount: 1,
          note: null,
          updatedAt: d1,
        ),
        RoutineLogRow(
          id: 2,
          routineId: 1,
          dateKey: formatRoutineDateKey(d2),
          completedCount: 1,
          note: null,
          updatedAt: d2,
        ),
        RoutineLogRow(
          id: 3,
          routineId: 2,
          dateKey: formatRoutineDateKey(d2),
          completedCount: 1,
          note: null,
          updatedAt: d2,
        ),
      ];

      final summary = FastingBannerService.computeAnalytics(
        today: today,
        activeDefinitions: defs,
        logsLast28Days: logs,
        hijriService: hijriService,
        hijriOffset: 0,
      );

      expect(summary.last28Days.length, 28);
      expect(summary.last28Days.last.isToday, isTrue);
      expect(summary.last28Days.last.intensityLevel, 0);
      expect(summary.last28Days[26].intensityLevel, 2); // 1/2 = 50%
      expect(summary.last28Days[25].intensityLevel, 3); // 2/2 = 100%
      expect(summary.activeDaysLast28, 2);
      expect(summary.currentRhythmDays, 2);
    });

    test('increments rhythm when today is also logged', () {
      final today = DateTime(2026, 12, 25);
      final defs = <RoutineDefinitionRow>[
        RoutineDefinitionRow(
          id: 1,
          key: 'duha',
          title: 'Duha',
          category: 'prayer',
          scheduleType: 'daily',
          targetCount: 1,
          isArchived: false,
          sortOrder: 0,
          createdAt: today,
        ),
      ];
      final d1 = today.subtract(const Duration(days: 1));
      final logs = <RoutineLogRow>[
        RoutineLogRow(
          id: 1,
          routineId: 1,
          dateKey: formatRoutineDateKey(today),
          completedCount: 1,
          note: null,
          updatedAt: today,
        ),
        RoutineLogRow(
          id: 2,
          routineId: 1,
          dateKey: formatRoutineDateKey(d1),
          completedCount: 1,
          note: null,
          updatedAt: d1,
        ),
      ];

      final summary = FastingBannerService.computeAnalytics(
        today: today,
        activeDefinitions: defs,
        logsLast28Days: logs,
        hijriService: hijriService,
        hijriOffset: 0,
      );

      expect(summary.currentRhythmDays, 2);
      expect(summary.activeDaysLast28, 2);
    });
  });
}
