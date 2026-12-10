/// Date parsing, formatting, and Week-1 +7-day recalculation helpers matching
/// the FinRoute web app (`DD/MM/YYYY` display, `YYYY-MM-DD` database storage).
abstract final class WeekDateUtils {
  static final RegExp _dmyRegex = RegExp(
    r'^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$',
  );
  static final RegExp _ymdRegex = RegExp(
    r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})$',
  );

  /// Parses `DD/MM/YYYY`, `DD-MM-YYYY`, `YYYY-MM-DD`, or ISO strings.
  /// Returns null if invalid (including overflow dates like 31/02/2026).
  static DateTime? parseFlexibleDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final trimmed = raw.trim();

    final dmy = _dmyRegex.firstMatch(trimmed);
    if (dmy != null) {
      final day = int.parse(dmy.group(1)!);
      final month = int.parse(dmy.group(2)!);
      final year = int.parse(dmy.group(3)!);
      final dt = DateTime(year, month, day);
      if (dt.year == year && dt.month == month && dt.day == day) {
        return dt;
      }
      return null;
    }

    final ymd = _ymdRegex.firstMatch(trimmed);
    if (ymd != null) {
      final year = int.parse(ymd.group(1)!);
      final month = int.parse(ymd.group(2)!);
      final day = int.parse(ymd.group(3)!);
      final dt = DateTime(year, month, day);
      if (dt.year == year && dt.month == month && dt.day == day) {
        return dt;
      }
      return null;
    }

    return DateTime.tryParse(trimmed);
  }

  /// Formats a [DateTime] as `DD/MM/YYYY` (or custom separator).
  static String formatDmy(DateTime date, {String separator = '/'}) {
    final dd = date.day.toString().padLeft(2, '0');
    final mm = date.month.toString().padLeft(2, '0');
    return '$dd$separator$mm$separator${date.year}';
  }

  /// Formats a [DateTime] as `YYYY-MM-DD` for Supabase `date` columns.
  static String formatIsoDate(DateTime date) {
    final dd = date.day.toString().padLeft(2, '0');
    final mm = date.month.toString().padLeft(2, '0');
    return '${date.year}-$mm-$dd';
  }

  /// Converts a display/flexible date string to `YYYY-MM-DD`, or null.
  static String? toIsoDate(String? raw) {
    final parsed = parseFlexibleDate(raw);
    return parsed == null ? null : formatIsoDate(parsed);
  }

  /// Converts a Supabase `YYYY-MM-DD` date string to `DD/MM/YYYY`.
  static String toDisplayDate(String? raw) {
    final parsed = parseFlexibleDate(raw);
    return parsed == null ? '' : formatDmy(parsed);
  }

  /// Computes a sequence of weekly dates (`count` items) spaced by +7 days
  /// starting from [weekOneDate].
  static List<String> recalculateWeeklyDates(
    DateTime weekOneDate,
    int count,
  ) {
    return List<String>.generate(
      count,
      (index) => formatDmy(
        DateTime(
          weekOneDate.year,
          weekOneDate.month,
          weekOneDate.day + (index * 7),
        ),
      ),
    );
  }

  /// Adds [months] calendar months while clamping end-of-month dates
  /// (e.g. Jan 31 + 1 month -> Feb 28/29), matching `addMonths` in the web app.
  static DateTime addMonthsClamped(DateTime date, int months) {
    final targetYear = date.year + ((date.month - 1 + months) ~/ 12);
    final targetMonth = ((date.month - 1 + months) % 12) + 1;
    final lastDayOfMonth = DateTime(targetYear, targetMonth + 1, 0).day;
    final clampedDay = date.day > lastDayOfMonth ? lastDayOfMonth : date.day;
    return DateTime(targetYear, targetMonth, clampedDay);
  }

  /// Returns midnight of the next Sunday strictly after [from] (matching
  /// "Remind me next Sunday" period snooze).
  static DateTime nextSundayMidnight(DateTime from) {
    final startOfDay = DateTime(from.year, from.month, from.day);
    final daysUntilSunday = DateTime.sunday - startOfDay.weekday;
    final offset = daysUntilSunday <= 0 ? daysUntilSunday + 7 : daysUntilSunday;
    return startOfDay.add(Duration(days: offset));
  }
}
