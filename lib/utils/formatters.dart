import 'package:intl/intl.dart';

/// Human-friendly date/time labels.
class Formatters {
  Formatters._();

  static String date(DateTime value) => DateFormat('EEE, d MMM yyyy').format(value);
  static String shortDate(DateTime value) => DateFormat('d MMM').format(value);
  static String time(DateTime value) => DateFormat('h:mm a').format(value);
  static String dayName(DateTime value) => DateFormat('EEE').format(value);

  /// "Today 5:00 PM", "Tomorrow", "Yesterday", "Overdue · 12 Dec", ...
  static String dueLabel(DateTime due, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(due.year, due.month, due.day);
    final diff = day.difference(today).inDays;
    final at = time(due);
    return switch (diff) {
      0 => 'Today · $at',
      1 => 'Tomorrow · $at',
      -1 => 'Yesterday · $at',
      < 0 => 'Overdue · ${shortDate(due)}',
      _ => '${shortDate(due)} · $at',
    };
  }

  static String greeting(DateTime now) {
    final hour = now.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static String duration(Duration value) {
    final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
