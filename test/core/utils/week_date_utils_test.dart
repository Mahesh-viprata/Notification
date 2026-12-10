import 'package:finroute_collect/core/utils/week_date_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WeekDateUtils', () {
    test('parses DD/MM/YYYY, DD-MM-YYYY, and YYYY-MM-DD formats', () {
      expect(
        WeekDateUtils.parseFlexibleDate('01/11/2026'),
        DateTime(2026, 11),
      );
      expect(
        WeekDateUtils.parseFlexibleDate('23-11-2026'),
        DateTime(2026, 11, 23),
      );
      expect(
        WeekDateUtils.parseFlexibleDate('2026-11-30'),
        DateTime(2026, 11, 30),
      );
    });

    test('rejects invalid calendar dates like 31/02/2026', () {
      expect(WeekDateUtils.parseFlexibleDate('31/02/2026'), isNull);
      expect(WeekDateUtils.parseFlexibleDate('not-a-date'), isNull);
      expect(WeekDateUtils.parseFlexibleDate(''), isNull);
    });

    test('recalculates subsequent weeks by +7 days from Week 1', () {
      final dates = WeekDateUtils.recalculateWeeklyDates(
        DateTime(2026, 11),
        4,
      );
      expect(
        dates,
        ['01/11/2026', '08/11/2026', '15/11/2026', '22/11/2026'],
      );
    });

    test('clamps end-of-month dates when adding months', () {
      expect(
        WeekDateUtils.addMonthsClamped(DateTime(2026, 1, 31), 1),
        DateTime(2026, 2, 28),
      );
      expect(
        WeekDateUtils.addMonthsClamped(DateTime(2026, 10, 31), 4),
        DateTime(2027, 2, 28),
      );
    });

    test('computes next Sunday midnight strictly in the future', () {
      // 2026-12-08 is a Tuesday -> next Sunday is 2026-12-13.
      expect(
        WeekDateUtils.nextSundayMidnight(DateTime(2026, 12, 8, 14, 30)),
        DateTime(2026, 12, 13),
      );
      // 2026-12-13 is a Sunday -> next Sunday is 2026-12-20.
      expect(
        WeekDateUtils.nextSundayMidnight(DateTime(2026, 12, 13, 9)),
        DateTime(2026, 12, 20),
      );
    });
  });
}
