/// Pure date-range helpers used by reports, budgets and the dashboard.
///
/// All ranges are **inclusive** of their start and end and use local
/// midnight timestamps, which keeps SQLite `BETWEEN` queries correct.
abstract final class DateRanges {
  static DateTime _midnight(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime _endOfDay(DateTime d) =>
      DateTime(d.year, d.month, d.day, 23, 59, 59, 999);

  static DateTime today() => _midnight(DateTime.now());

  static DateTime endOfToday() => _endOfDay(DateTime.now());

  static ({DateTime start, DateTime end}) todayRange() =>
      (start: today(), end: endOfToday());

  static ({DateTime start, DateTime end}) yesterdayRange() {
    final t = today();
    return (
      start: t.subtract(const Duration(days: 1)),
      end: _endOfDay(t.subtract(const Duration(days: 1))),
    );
  }

  static ({DateTime start, DateTime end}) thisWeekRange({DateTime? now}) {
    final day = _midnight(now ?? DateTime.now());
    final start = day.subtract(Duration(days: day.weekday - 1));
    return (start: start, end: _endOfDay(start.add(const Duration(days: 6))));
  }

  static ({DateTime start, DateTime end}) thisMonthRange({DateTime? now}) {
    final day = _midnight(now ?? DateTime.now());
    final start = DateTime(day.year, day.month, 1);
    return (start: start, end: _endOfDay(DateTime(day.year, day.month + 1, 0)));
  }

  static ({DateTime start, DateTime end}) lastMonthRange({DateTime? now}) {
    final day = _midnight(now ?? DateTime.now());
    final start = DateTime(day.year, day.month - 1, 1);
    return (start: start, end: _endOfDay(DateTime(day.year, day.month, 0)));
  }

  static ({DateTime start, DateTime end}) thisYearRange({DateTime? now}) {
    final day = _midnight(now ?? DateTime.now());
    return (
      start: DateTime(day.year, 1, 1),
      end: _endOfDay(DateTime(day.year, 12, 31)),
    );
  }

  /// Inclusive range for an arbitrary [date] — used by daily reports.
  static ({DateTime start, DateTime end}) forDay(DateTime date) {
    final day = _midnight(date);
    return (start: day, end: _endOfDay(day));
  }

  /// Inclusive range for [year] and [month] (1-12).
  static ({DateTime start, DateTime end}) forMonth(int year, int month) {
    final start = DateTime(year, month, 1);
    return (start: start, end: _endOfDay(DateTime(year, month + 1, 0)));
  }

  /// Inclusive range for a full [year].
  static ({DateTime start, DateTime end}) forYear(int year) =>
      (start: DateTime(year, 1, 1), end: _endOfDay(DateTime(year, 12, 31)));

  /// Returns the first day of the month containing [date].
  static DateTime monthStart(DateTime date) =>
      DateTime(date.year, date.month, 1);

  /// Total days in a given month.
  static int daysInMonth(int year, int month) =>
      DateTime(year, month + 1, 0).day;
}
