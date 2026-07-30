/// Weekday index used across schedule: 0 = Sunday … 6 = Saturday.
/// Matches Dart [DateTime.weekday] where Mon=1 … Sun=7 via `% 7`.
class ScheduleWeekday {
  ScheduleWeekday._();

  static const labels = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];

  static int indexOf(DateTime date) => date.weekday % 7;

  static String labelOf(DateTime date) => labels[indexOf(date)];

  static DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

  static DateTime startOfWeek(DateTime date) {
    final d = dateOnly(date);
    return d.subtract(Duration(days: indexOf(d)));
  }

  static List<DateTime> daysInWeek(DateTime anchor) {
    final start = startOfWeek(anchor);
    return List.generate(7, (i) => start.add(Duration(days: i)));
  }
}
