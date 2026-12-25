import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/features/calendar/data/hijri_calendar_service.dart';
import 'package:istiqamati/features/routines/data/default_sunnah_routines.dart';
import 'package:istiqamati/features/routines/domain/routine_models.dart';

/// Pure service computing contextual Sunnah fasting reminders and local
/// 28-day emerald consistency heatmap + gentle streak analytics.
class FastingBannerService {
  const FastingBannerService({
    this._hijriService = const HijriCalendarService(),
  });

  final HijriCalendarService _hijriService;

  /// Evaluates the highest-priority fasting reminder banner for [date],
  /// strictly applying [hijriOffset] (`-2..+2`).
  FastingBannerContext evaluate({
    required DateTime date,
    int hijriOffset = 0,
  }) {
    final norm = normalizeRoutineDate(date);
    final todayHijri = _hijriService.toHijri(norm, offsetDays: hijriOffset);
    final tomorrow = DateTime(norm.year, norm.month, norm.day + 1);
    final tomorrowHijri = _hijriService.toHijri(
      tomorrow,
      offsetDays: hijriOffset,
    );

    final isTodayMonThu =
        norm.weekday == DateTime.monday || norm.weekday == DateTime.thursday;

    // 1. Ongoing White Days (13, 14, 15 Hijri)
    if (_hijriService.isWhiteDay(todayHijri.day)) {
      return FastingBannerContext(
        kind: FastingBannerKind.whiteDaysOngoing,
        daysUntil: 0,
        hijriDay: todayHijri.day,
        hijriMonth: todayHijri.month,
        hijriYear: todayHijri.year,
        isAlsoMondayOrThursdayToday: isTodayMonThu,
        weekdayOfFast: isTodayMonThu ? norm.weekday : null,
      );
    }

    // 2. White Days start tomorrow (day 12 Hijri)
    if (tomorrowHijri.day == 13) {
      return FastingBannerContext(
        kind: FastingBannerKind.whiteDaysSoon,
        daysUntil: 1,
        hijriDay: todayHijri.day,
        hijriMonth: todayHijri.month,
        hijriYear: todayHijri.year,
        isAlsoMondayOrThursdayToday: isTodayMonThu,
      );
    }

    // 3. Tomorrow is Monday
    if (tomorrow.weekday == DateTime.monday) {
      return FastingBannerContext(
        kind: FastingBannerKind.tomorrowMonday,
        daysUntil: 1,
        hijriDay: todayHijri.day,
        hijriMonth: todayHijri.month,
        hijriYear: todayHijri.year,
        isAlsoMondayOrThursdayToday: false,
        weekdayOfFast: DateTime.monday,
      );
    }

    // 4. Tomorrow is Thursday
    if (tomorrow.weekday == DateTime.thursday) {
      return FastingBannerContext(
        kind: FastingBannerKind.tomorrowThursday,
        daysUntil: 1,
        hijriDay: todayHijri.day,
        hijriMonth: todayHijri.month,
        hijriYear: todayHijri.year,
        isAlsoMondayOrThursdayToday: false,
        weekdayOfFast: DateTime.thursday,
      );
    }

    // 5. White Days begin in 2–3 days
    for (var offset = 2; offset <= 3; offset++) {
      final candidate = DateTime(norm.year, norm.month, norm.day + offset);
      final h = _hijriService.toHijri(candidate, offsetDays: hijriOffset);
      if (h.day == 13) {
        return FastingBannerContext(
          kind: FastingBannerKind.whiteDaysSoon,
          daysUntil: offset,
          hijriDay: todayHijri.day,
          hijriMonth: todayHijri.month,
          hijriYear: todayHijri.year,
          isAlsoMondayOrThursdayToday: isTodayMonThu,
        );
      }
    }

    // 6. Today is Monday
    if (norm.weekday == DateTime.monday) {
      return FastingBannerContext(
        kind: FastingBannerKind.todayMonday,
        daysUntil: 0,
        hijriDay: todayHijri.day,
        hijriMonth: todayHijri.month,
        hijriYear: todayHijri.year,
        isAlsoMondayOrThursdayToday: true,
        weekdayOfFast: DateTime.monday,
      );
    }

    // 7. Today is Thursday
    if (norm.weekday == DateTime.thursday) {
      return FastingBannerContext(
        kind: FastingBannerKind.todayThursday,
        daysUntil: 0,
        hijriDay: todayHijri.day,
        hijriMonth: todayHijri.month,
        hijriYear: todayHijri.year,
        isAlsoMondayOrThursdayToday: true,
        weekdayOfFast: DateTime.thursday,
      );
    }

    // 8. Otherwise countdown to nearest Monday or Thursday
    var daysUntil = 1;
    var nextWeekday = DateTime.monday;
    for (var i = 1; i <= 7; i++) {
      final d = DateTime(norm.year, norm.month, norm.day + i);
      if (d.weekday == DateTime.monday || d.weekday == DateTime.thursday) {
        daysUntil = i;
        nextWeekday = d.weekday;
        break;
      }
    }
    return FastingBannerContext(
      kind: FastingBannerKind.upcomingSunnah,
      daysUntil: daysUntil,
      hijriDay: todayHijri.day,
      hijriMonth: todayHijri.month,
      hijriYear: todayHijri.year,
      isAlsoMondayOrThursdayToday: false,
      weekdayOfFast: nextWeekday,
    );
  }

  /// Computes a calm 28-day emerald consistency heatmap and gentle,
  /// non-punitive rhythm streak entirely on device.
  static RoutineAnalyticsSummary computeAnalytics({
    required DateTime today,
    required List<RoutineDefinitionRow> activeDefinitions,
    required List<RoutineLogRow> logsLast28Days,
    required HijriCalendarService hijriService,
    required int hijriOffset,
  }) {
    final todayNorm = normalizeRoutineDate(today);
    final defById = <int, RoutineDefinitionRow>{
      for (final d in activeDefinitions) d.id: d,
    };

    // Map `dateKey -> (completedTargets, anyProgressCount)`
    final completedByDay = <String, int>{};
    final partialByDay = <String, int>{};

    for (final log in logsLast28Days) {
      final def = defById[log.routineId];
      if (def == null || log.completedCount <= 0) continue;
      partialByDay[log.dateKey] = (partialByDay[log.dateKey] ?? 0) + 1;
      if (log.completedCount >= def.targetCount) {
        completedByDay[log.dateKey] = (completedByDay[log.dateKey] ?? 0) + 1;
      }
    }

    final cells = <HeatmapDayCell>[];
    var activeDays = 0;

    for (var daysAgo = 27; daysAgo >= 0; daysAgo--) {
      final day = DateTime(
        todayNorm.year,
        todayNorm.month,
        todayNorm.day - daysAgo,
      );
      final key = formatRoutineDateKey(day);
      final scheduledCount = activeDefinitions
          .where(
            (def) => isRoutineScheduledOnDate(
              RoutineScheduleType.fromDbValue(def.scheduleType),
              day,
              hijriService,
              hijriOffset,
            ),
          )
          .length;

      final completedCount = completedByDay[key] ?? 0;
      final partialCount = partialByDay[key] ?? 0;
      final denom = scheduledCount > 0 ? scheduledCount : 1;
      final ratio = (completedCount / denom).clamp(0.0, 1.0);

      final int level;
      if (completedCount == 0 && partialCount == 0) {
        level = 0;
      } else if (ratio >= 0.80) {
        level = 3;
      } else if (ratio >= 0.40) {
        level = 2;
      } else {
        level = 1;
      }

      if (completedCount > 0 || partialCount > 0) {
        activeDays++;
      }

      cells.add(
        HeatmapDayCell(
          date: day,
          dateKey: key,
          completedCount: completedCount,
          scheduledCount: scheduledCount,
          completionRatio: ratio,
          intensityLevel: level,
          isToday: daysAgo == 0,
        ),
      );
    }

    // Gentle non-punitive rhythm streak:
    // If today isn't logged yet, start checking from yesterday so users aren't
    // penalized mid-day before completing their evening routines.
    var rhythm = 0;
    final lastIndex = cells.length - 1;
    final startIdx =
        (cells[lastIndex].completedCount > 0 || cells[lastIndex].intensityLevel > 0)
        ? lastIndex
        : lastIndex - 1;

    for (var i = startIdx; i >= 0; i--) {
      if (cells[i].intensityLevel > 0) {
        rhythm++;
      } else {
        break;
      }
    }

    return RoutineAnalyticsSummary(
      currentRhythmDays: rhythm,
      activeDaysLast28: activeDays,
      last28Days: cells,
    );
  }
}
