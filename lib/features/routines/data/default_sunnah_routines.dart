import 'package:istiqamati/features/calendar/data/hijri_calendar_service.dart';
import 'package:istiqamati/features/routines/domain/routine_models.dart';

/// All 11 built-in optional Sunnah routines seeded on first launch.
/// Users can enable, hide, edit, or add unlimited custom habits.
const List<DefaultSunnahRoutineSpec> kDefaultSunnahRoutines =
    <DefaultSunnahRoutineSpec>[
      // Voluntary Prayers
      DefaultSunnahRoutineSpec(
        key: 'duha',
        defaultTitle: 'Duha',
        category: RoutineCategory.prayer,
        scheduleType: RoutineScheduleType.daily,
        targetCount: 1,
        sortOrder: 0,
      ),
      DefaultSunnahRoutineSpec(
        key: 'rawatib',
        defaultTitle: "Rawatib (12 rak'at)",
        category: RoutineCategory.prayer,
        scheduleType: RoutineScheduleType.daily,
        targetCount: 12,
        sortOrder: 1,
      ),
      DefaultSunnahRoutineSpec(
        key: 'witr',
        defaultTitle: 'Witr Prayer',
        category: RoutineCategory.prayer,
        scheduleType: RoutineScheduleType.daily,
        targetCount: 1,
        sortOrder: 2,
      ),
      DefaultSunnahRoutineSpec(
        key: 'qiyam',
        defaultTitle: 'Qiyam al-Layl',
        category: RoutineCategory.prayer,
        scheduleType: RoutineScheduleType.daily,
        targetCount: 1,
        sortOrder: 3,
      ),

      // Fasting
      DefaultSunnahRoutineSpec(
        key: 'mon_thu_fast',
        defaultTitle: 'Mon / Thu Sunnah Fast',
        category: RoutineCategory.fasting,
        scheduleType: RoutineScheduleType.monThu,
        targetCount: 1,
        sortOrder: 4,
      ),
      DefaultSunnahRoutineSpec(
        key: 'white_days_fast',
        defaultTitle: 'White Days',
        category: RoutineCategory.fasting,
        scheduleType: RoutineScheduleType.hijriWhiteDays,
        targetCount: 1,
        sortOrder: 5,
      ),

      // Dhikr & Quran
      DefaultSunnahRoutineSpec(
        key: 'adhkar_sabah',
        defaultTitle: 'Adhkar Sabah',
        category: RoutineCategory.dhikr,
        scheduleType: RoutineScheduleType.daily,
        targetCount: 1,
        sortOrder: 6,
      ),
      DefaultSunnahRoutineSpec(
        key: 'adhkar_masaa',
        defaultTitle: 'Adhkar Masaa',
        category: RoutineCategory.dhikr,
        scheduleType: RoutineScheduleType.daily,
        targetCount: 1,
        sortOrder: 7,
      ),
      DefaultSunnahRoutineSpec(
        key: 'quran_wird',
        defaultTitle: 'Quran Wird',
        category: RoutineCategory.dhikr,
        scheduleType: RoutineScheduleType.daily,
        targetCount: 4,
        sortOrder: 8,
      ),

      // Charity & Character
      DefaultSunnahRoutineSpec(
        key: 'daily_sadaqah',
        defaultTitle: 'Daily Sadaqah',
        category: RoutineCategory.charity,
        scheduleType: RoutineScheduleType.daily,
        targetCount: 1,
        sortOrder: 9,
      ),
      DefaultSunnahRoutineSpec(
        key: 'silat_rahim',
        defaultTitle: 'Call / Visit Parents',
        category: RoutineCategory.charity,
        scheduleType: RoutineScheduleType.daily,
        targetCount: 1,
        sortOrder: 10,
      ),
    ];

/// Determines whether a routine with [scheduleType] applies to [date],
/// honoring the user's `±2` day lunar sighting offset for White Days.
bool isRoutineScheduledOnDate(
  RoutineScheduleType scheduleType,
  DateTime date,
  HijriCalendarService hijriService,
  int hijriOffset,
) {
  return switch (scheduleType) {
    RoutineScheduleType.daily || RoutineScheduleType.weekly => true,
    RoutineScheduleType.monThu =>
      date.weekday == DateTime.monday || date.weekday == DateTime.thursday,
    RoutineScheduleType.hijriWhiteDays => hijriService.isWhiteDay(
      hijriService.toHijri(date, offsetDays: hijriOffset).day,
    ),
  };
}
