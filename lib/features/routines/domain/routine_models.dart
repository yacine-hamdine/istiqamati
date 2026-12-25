import 'package:istiqamati/core/database/app_database.dart';

/// Categories for Istiqama worship & character routines.
enum RoutineCategory {
  prayer('prayer'),
  fasting('fasting'),
  dhikr('dhikr'),
  charity('charity'),
  custom('custom');

  const RoutineCategory(this.dbValue);
  final String dbValue;

  static RoutineCategory fromDbValue(String value) {
    return switch (value) {
      'prayer' => RoutineCategory.prayer,
      'fasting' => RoutineCategory.fasting,
      'dhikr' => RoutineCategory.dhikr,
      'charity' => RoutineCategory.charity,
      _ => RoutineCategory.custom,
    };
  }
}

/// Schedule recurrence types matching `RoutineDefinitionsTable.scheduleType`.
enum RoutineScheduleType {
  daily('daily'),
  weekly('weekly'),
  monThu('mon_thu'),
  hijriWhiteDays('hijri_white_days');

  const RoutineScheduleType(this.dbValue);
  final String dbValue;

  static RoutineScheduleType fromDbValue(String value) {
    return switch (value) {
      'weekly' => RoutineScheduleType.weekly,
      'mon_thu' => RoutineScheduleType.monThu,
      'hijri_white_days' => RoutineScheduleType.hijriWhiteDays,
      _ => RoutineScheduleType.daily,
    };
  }
}

/// Specification for a built-in optional Sunnah routine seeded on first launch.
class DefaultSunnahRoutineSpec {
  const DefaultSunnahRoutineSpec({
    required this.key,
    required this.defaultTitle,
    required this.category,
    required this.scheduleType,
    required this.targetCount,
    required this.sortOrder,
  });

  final String key;
  final String defaultTitle;
  final RoutineCategory category;
  final RoutineScheduleType scheduleType;
  final int targetCount;
  final int sortOrder;
}

/// Local daily reminder time stored per routine ID in `SharedPreferences`.
class RoutineReminderTime {
  const RoutineReminderTime({
    required this.hour,
    required this.minute,
  });

  final int hour;
  final int minute;

  String toStorageString() {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String formatLabel() => toStorageString();

  static RoutineReminderTime? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final parts = raw.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return RoutineReminderTime(hour: h, minute: m);
  }
}

/// Combined view of a routine definition and its logged state for a selected day.
class RoutineItemView {
  const RoutineItemView({
    required this.definition,
    required this.completedCount,
    required this.isScheduledForSelectedDay,
    this.reminderTime,
  });

  final RoutineDefinitionRow definition;
  final int completedCount;
  final bool isScheduledForSelectedDay;
  final RoutineReminderTime? reminderTime;

  bool get isCompleted => completedCount >= definition.targetCount;
  RoutineCategory get category =>
      RoutineCategory.fromDbValue(definition.category);
  RoutineScheduleType get scheduleType =>
      RoutineScheduleType.fromDbValue(definition.scheduleType);
}

/// Contextual fasting banner states computed from Hijri + Gregorian calendar.
enum FastingBannerKind {
  whiteDaysOngoing,
  whiteDaysSoon,
  tomorrowMonday,
  tomorrowThursday,
  todayMonday,
  todayThursday,
  upcomingSunnah,
}

/// Result returned by `FastingBannerService.evaluate`.
class FastingBannerContext {
  const FastingBannerContext({
    required this.kind,
    required this.daysUntil,
    required this.hijriDay,
    required this.hijriMonth,
    required this.hijriYear,
    required this.isAlsoMondayOrThursdayToday,
    this.weekdayOfFast,
  });

  final FastingBannerKind kind;
  final int daysUntil;
  final int hijriDay;
  final int hijriMonth;
  final int hijriYear;
  final bool isAlsoMondayOrThursdayToday;
  final int? weekdayOfFast;
}

/// Single day tile in the 28-day calm emerald consistency heatmap.
class HeatmapDayCell {
  const HeatmapDayCell({
    required this.date,
    required this.dateKey,
    required this.completedCount,
    required this.scheduledCount,
    required this.completionRatio,
    required this.intensityLevel,
    required this.isToday,
  });

  final DateTime date;
  final String dateKey;
  final int completedCount;
  final int scheduledCount;
  final double completionRatio;

  /// Calm 4-level bucket: `0` (quiet), `1` (soft), `2` (medium), `3` (steady).
  final int intensityLevel;
  final bool isToday;
}

/// Private local analytics summary computed strictly on device.
class RoutineAnalyticsSummary {
  const RoutineAnalyticsSummary({
    required this.currentRhythmDays,
    required this.activeDaysLast28,
    required this.last28Days,
  });

  final int currentRhythmDays;
  final int activeDaysLast28;
  final List<HeatmapDayCell> last28Days;

  static const RoutineAnalyticsSummary empty = RoutineAnalyticsSummary(
    currentRhythmDays: 0,
    activeDaysLast28: 0,
    last28Days: <HeatmapDayCell>[],
  );
}

/// Normalizes a [DateTime] to local midnight.
DateTime normalizeRoutineDate(DateTime date) =>
    DateTime(date.year, date.month, date.day);

/// Formats a [DateTime] as an ISO `YYYY-MM-DD` date key matching Drift logs.
String formatRoutineDateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}
