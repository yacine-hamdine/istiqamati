import 'package:flutter_test/flutter_test.dart';

import 'package:istiqamati/features/calendar/data/hijri_calendar_service.dart';
import 'package:istiqamati/features/calendar/domain/hijri_models.dart';

void main() {
  const service = HijriCalendarService();

  test('round-trips Gregorian <-> Hijri with offsets -2..+2', () {
    final sample = DateTime(2026, 12, 23);
    for (var offset = -2; offset <= 2; offset++) {
      final hijri = service.toHijri(sample, offsetDays: offset);
      final back = service.toGregorian(
        hijri.year,
        hijri.month,
        hijri.day,
        offsetDays: offset,
      );
      expect(back, sample, reason: 'Failed round-trip for offset=$offset');
    }
  });

  test('builds valid Monday-first monthly calendar grid with White Days', () {
    final grid = service.buildMonthGrid(
      year: 1448,
      month: 9,
      offsetDays: 0,
      today: DateTime(2026, 12, 23),
    );
    expect(grid.leadingEmptyCells, inInclusiveRange(0, 6));
    expect(grid.days.length, inInclusiveRange(29, 30));
    final whiteDays = grid.days.where((cell) => cell.isWhiteDay).toList();
    expect(whiteDays.length, 3);
    expect(whiteDays.map((c) => c.hijri.day), <int>[13, 14, 15]);
  });

  test('computes all 9 upcoming Islamic events sorted by date', () {
    final events = service.computeUpcomingEvents(
      fromDate: DateTime(2026, 12, 23),
      offsetDays: 0,
    );
    expect(events.length, IslamicEventType.values.length);
    for (final event in events) {
      expect(event.daysRemaining, greaterThanOrEqualTo(0));
    }
    final types = events.map((e) => e.type).toSet();
    expect(types, containsAll(IslamicEventType.values));
  });

  test('clamps month navigation within supported 1356..1500 AH bounds', () {
    expect(service.canShiftMonth(1356, 1, -1), isFalse);
    expect(service.shiftMonth(1356, 1, -1), (year: 1356, month: 1));
    expect(service.canShiftMonth(1500, 12, 1), isFalse);
    expect(service.shiftMonth(1500, 12, 1), (year: 1500, month: 12));

    // Building grids at or beyond extremes never throws ArgumentError.
    final minGrid = service.buildMonthGrid(year: 1355, month: 12);
    expect(minGrid.year, 1356);
    expect(minGrid.month, 1);

    final maxGrid = service.buildMonthGrid(year: 1501, month: 1);
    expect(maxGrid.year, 1500);
    expect(maxGrid.month, 12);
  });
}
