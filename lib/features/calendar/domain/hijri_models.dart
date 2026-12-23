/// Pure Dart domain models for the offline Hijri/Gregorian calendar and
/// Islamic events engine.
library;

/// Immutable Hijri calendar date with its corresponding local Gregorian date.
class HijriDateValue {
  const HijriDateValue({
    required this.year,
    required this.month,
    required this.day,
    required this.gregorianDate,
    required this.monthLength,
  });

  final int year;
  final int month;
  final int day;
  final DateTime gregorianDate;
  final int monthLength;

  bool get isWhiteDay => day >= 13 && day <= 15;
  bool get isOddLastTenRamadan => month == 9 && day >= 21 && day.isOdd;
}

/// Core annual and monthly Islamic observances computed offline.
enum IslamicEventType {
  ramadanStart,
  laylatAlQadr,
  eidAlFitr,
  dhulHijjahFirstTen,
  dayOfArafah,
  eidAlAdha,
  islamicNewYear,
  ashura,
  whiteDays,
}

/// Computed occurrence and countdown for a single Islamic observance.
class IslamicEventOccurrence {
  const IslamicEventOccurrence({
    required this.type,
    required this.hijriYear,
    required this.hijriMonth,
    required this.hijriDay,
    required this.gregorianDate,
    required this.daysRemaining,
    required this.isOngoing,
  });

  final IslamicEventType type;
  final int hijriYear;
  final int hijriMonth;
  final int hijriDay;
  final DateTime gregorianDate;
  final int daysRemaining;
  final bool isOngoing;
}

/// Single cell inside a monthly Hijri/Gregorian calendar grid.
class HijriCalendarDayCell {
  const HijriCalendarDayCell({
    required this.hijri,
    required this.isToday,
    required this.isWhiteDay,
    required this.isSpecialEventDay,
  });

  final HijriDateValue hijri;
  final bool isToday;
  final bool isWhiteDay;
  final bool isSpecialEventDay;
}

/// Complete month grid model for the dual Hijri/Gregorian calendar UI.
class HijriMonthCalendar {
  const HijriMonthCalendar({
    required this.year,
    required this.month,
    required this.leadingEmptyCells,
    required this.days,
    required this.firstGregorian,
    required this.lastGregorian,
  });

  final int year;
  final int month;

  /// Number of leading empty slots assuming a Monday-first week (`0..6`).
  final int leadingEmptyCells;

  final List<HijriCalendarDayCell> days;
  final DateTime firstGregorian;
  final DateTime lastGregorian;
}
