import 'package:hijri/hijri_calendar.dart';

import 'package:istiqamati/features/calendar/domain/hijri_models.dart';

/// 100% offline Hijri/Gregorian converter and Islamic events countdown engine
/// supporting user-configurable `±2` day lunar sighting adjustments.
class HijriCalendarService {
  const HijriCalendarService();

  static const Map<int, String> _monthsEn = <int, String>{
    1: 'Muharram',
    2: 'Safar',
    3: "Rabi' al-Awwal",
    4: "Rabi' al-Thani",
    5: 'Jumada al-Ula',
    6: 'Jumada al-Akhirah',
    7: 'Rajab',
    8: "Sha'ban",
    9: 'Ramadan',
    10: 'Shawwal',
    11: "Dhul Qi'dah",
    12: 'Dhul Hijjah',
  };

  static const Map<int, String> _monthsFr = <int, String>{
    1: 'Mouharram',
    2: 'Safar',
    3: "Rabi' al-Awwal",
    4: "Rabi' al-Thani",
    5: 'Joumada al-Oula',
    6: 'Joumada al-Akhira',
    7: 'Rajab',
    8: 'Chaabane',
    9: 'Ramadan',
    10: 'Chawwal',
    11: 'Dhoul Qiida',
    12: 'Dhoul Hijja',
  };

  static const Map<int, String> _monthsAr = <int, String>{
    1: 'محرم',
    2: 'صفر',
    3: 'ربيع الأول',
    4: 'ربيع الآخر',
    5: 'جمادى الأولى',
    6: 'جمادى الآخرة',
    7: 'رجب',
    8: 'شعبان',
    9: 'رمضان',
    10: 'شوال',
    11: 'ذو القعدة',
    12: 'ذو الحجة',
  };

  /// Returns a localized Hijri month name without mutating global static state.
  String monthName(int month, String languageCode) {
    return switch (languageCode) {
      'ar' => _monthsAr[month] ?? '',
      'fr' => _monthsFr[month] ?? '',
      _ => _monthsEn[month] ?? '',
    };
  }

  /// Converts a Gregorian date into a [HijriDateValue], applying [offsetDays]
  /// (`-2..+2`) for local moon sighting alignment.
  HijriDateValue toHijri(DateTime gregorian, {int offsetDays = 0}) {
    final normalized = DateTime(gregorian.year, gregorian.month, gregorian.day);
    final shifted = normalized.add(Duration(days: offsetDays.clamp(-2, 2)));
    final h = HijriCalendar.fromDate(shifted);

    return HijriDateValue(
      year: h.hYear,
      month: h.hMonth,
      day: h.hDay,
      gregorianDate: normalized,
      monthLength: h.lengthOfMonth,
    );
  }

  /// Converts a Hijri date back to its local Gregorian date applying the exact
  /// inverse of [offsetDays].
  DateTime toGregorian(
    int hYear,
    int hMonth,
    int hDay, {
    int offsetDays = 0,
  }) {
    final base = HijriCalendar().hijriToGregorian(hYear, hMonth, hDay);
    return DateTime(
      base.year,
      base.month,
      base.day,
    ).subtract(Duration(days: offsetDays.clamp(-2, 2)));
  }

  /// Returns the number of days in the specified Hijri month (29 or 30).
  int daysInMonth(int hYear, int hMonth) {
    return HijriCalendar().getDaysInMonth(hYear, hMonth);
  }

  bool isWhiteDay(int hDay) => hDay >= 13 && hDay <= 15;

  bool isOddLastTenRamadan(int hMonth, int hDay) =>
      hMonth == 9 && hDay >= 21 && hDay.isOdd;

  /// Advances a `(year, month)` Hijri pair by [deltaMonths].
  ({int year, int month}) shiftMonth(int year, int month, int deltaMonths) {
    final total = (year * 12) + (month - 1) + deltaMonths;
    final nextYear = total ~/ 12;
    final nextMonth = (total % 12) + 1;
    return (year: nextYear, month: nextMonth);
  }

  /// Builds a Monday-first dual calendar grid for the requested Hijri month.
  HijriMonthCalendar buildMonthGrid({
    required int year,
    required int month,
    int offsetDays = 0,
    DateTime? today,
  }) {
    final now = today ?? DateTime.now();
    final todayNorm = DateTime(now.year, now.month, now.day);
    final length = daysInMonth(year, month);
    final firstGregorian = toGregorian(year, month, 1, offsetDays: offsetDays);
    final leadingEmptyCells = (firstGregorian.weekday - DateTime.monday) % 7;

    final cells = <HijriCalendarDayCell>[];
    for (var day = 1; day <= length; day++) {
      final greg = firstGregorian.add(Duration(days: day - 1));
      final hijri = HijriDateValue(
        year: year,
        month: month,
        day: day,
        gregorianDate: greg,
        monthLength: length,
      );
      cells.add(
        HijriCalendarDayCell(
          hijri: hijri,
          isToday: greg == todayNorm,
          isWhiteDay: isWhiteDay(day),
          isSpecialEventDay: _isKeyEventDay(month, day),
        ),
      );
    }

    return HijriMonthCalendar(
      year: year,
      month: month,
      leadingEmptyCells: leadingEmptyCells,
      days: cells,
      firstGregorian: firstGregorian,
      lastGregorian: firstGregorian.add(Duration(days: length - 1)),
    );
  }

  /// Computes next occurrences and countdowns for all 9 core Islamic events.
  List<IslamicEventOccurrence> computeUpcomingEvents({
    DateTime? fromDate,
    int offsetDays = 0,
  }) {
    final now = fromDate ?? DateTime.now();
    final todayNorm = DateTime(now.year, now.month, now.day);
    final todayHijri = toHijri(todayNorm, offsetDays: offsetDays);
    final y = todayHijri.year;

    IslamicEventOccurrence annualEvent(
      IslamicEventType type,
      int hMonth,
      int hDay, {
      int ongoingEndDay = -1,
    }) {
      var targetYear = y;
      var greg = toGregorian(targetYear, hMonth, hDay, offsetDays: offsetDays);
      var isOngoing = false;

      if (ongoingEndDay > 0 &&
          todayHijri.month == hMonth &&
          todayHijri.day >= hDay &&
          todayHijri.day <= ongoingEndDay) {
        isOngoing = true;
      } else if (greg.isBefore(todayNorm)) {
        targetYear = y + 1;
        greg = toGregorian(targetYear, hMonth, hDay, offsetDays: offsetDays);
      }

      final diff = isOngoing ? 0 : greg.difference(todayNorm).inDays;
      return IslamicEventOccurrence(
        type: type,
        hijriYear: targetYear,
        hijriMonth: hMonth,
        hijriDay: hDay,
        gregorianDate: greg,
        daysRemaining: diff < 0 ? 0 : diff,
        isOngoing: isOngoing,
      );
    }

    // Next odd night of Laylat al-Qadr (21, 23, 25, 27, 29 Ramadan)
    IslamicEventOccurrence laylatAlQadr() {
      const oddNights = <int>[21, 23, 25, 27, 29];
      if (todayHijri.month == 9) {
        for (final night in oddNights) {
          if (todayHijri.day <= night) {
            final greg = toGregorian(y, 9, night, offsetDays: offsetDays);
            return IslamicEventOccurrence(
              type: IslamicEventType.laylatAlQadr,
              hijriYear: y,
              hijriMonth: 9,
              hijriDay: night,
              gregorianDate: greg,
              daysRemaining: greg.difference(todayNorm).inDays.clamp(0, 400),
              isOngoing: todayHijri.day == night,
            );
          }
        }
      }
      final targetYear = todayHijri.month >= 9 ? y + 1 : y;
      final greg = toGregorian(targetYear, 9, 27, offsetDays: offsetDays);
      return IslamicEventOccurrence(
        type: IslamicEventType.laylatAlQadr,
        hijriYear: targetYear,
        hijriMonth: 9,
        hijriDay: 27,
        gregorianDate: greg,
        daysRemaining: greg.difference(todayNorm).inDays.clamp(0, 400),
        isOngoing: false,
      );
    }

    // Next monthly White Days (13, 14, 15)
    IslamicEventOccurrence nextWhiteDays() {
      if (todayHijri.day >= 13 && todayHijri.day <= 15) {
        return IslamicEventOccurrence(
          type: IslamicEventType.whiteDays,
          hijriYear: y,
          hijriMonth: todayHijri.month,
          hijriDay: 13,
          gregorianDate: toGregorian(
            y,
            todayHijri.month,
            13,
            offsetDays: offsetDays,
          ),
          daysRemaining: 0,
          isOngoing: true,
        );
      }

      final targetMonth = todayHijri.day < 13
          ? (year: y, month: todayHijri.month)
          : shiftMonth(y, todayHijri.month, 1);
      final greg = toGregorian(
        targetMonth.year,
        targetMonth.month,
        13,
        offsetDays: offsetDays,
      );
      return IslamicEventOccurrence(
        type: IslamicEventType.whiteDays,
        hijriYear: targetMonth.year,
        hijriMonth: targetMonth.month,
        hijriDay: 13,
        gregorianDate: greg,
        daysRemaining: greg.difference(todayNorm).inDays.clamp(0, 400),
        isOngoing: false,
      );
    }

    final events = <IslamicEventOccurrence>[
      annualEvent(IslamicEventType.ramadanStart, 9, 1, ongoingEndDay: 30),
      laylatAlQadr(),
      annualEvent(IslamicEventType.eidAlFitr, 10, 1),
      annualEvent(
        IslamicEventType.dhulHijjahFirstTen,
        12,
        1,
        ongoingEndDay: 9,
      ),
      annualEvent(IslamicEventType.dayOfArafah, 12, 9),
      annualEvent(IslamicEventType.eidAlAdha, 12, 10),
      annualEvent(IslamicEventType.islamicNewYear, 1, 1),
      annualEvent(IslamicEventType.ashura, 1, 10, ongoingEndDay: 10),
      nextWhiteDays(),
    ];

    events.sort((a, b) {
      if (a.isOngoing != b.isOngoing) return a.isOngoing ? -1 : 1;
      return a.daysRemaining.compareTo(b.daysRemaining);
    });
    return events;
  }

  bool _isKeyEventDay(int month, int day) {
    return (month == 1 && (day == 1 || day == 9 || day == 10)) ||
        (month == 9 && (day == 1 || (day >= 21 && day.isOdd))) ||
        (month == 10 && day == 1) ||
        (month == 12 && (day == 9 || day == 10));
  }
}
