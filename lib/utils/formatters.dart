import 'package:material_ui/material_ui.dart';

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
const _monthsLong = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];

String weekdayShort(DateTime date) => _weekdays[date.weekday - 1];

String monthShort(DateTime date) => _months[date.month - 1];

String monthYear(DateTime date) =>
    '${_monthsLong[date.month - 1]} ${date.year}';

/// e.g. "Mon, 14 Dec 2026".
String formatDate(DateTime date) =>
    '${weekdayShort(date)}, ${date.day} ${monthShort(date)} ${date.year}';

String formatFee(int fee) => '₹$fee';

String formatTime(BuildContext context, DateTime dateTime) =>
    MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(dateTime));

/// Up to two initials, ignoring a leading "Dr." title.
String initialsOf(String name) {
  final parts = name
      .replaceFirst(RegExp(r'^Dr\.?\s+'), '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) {
    return '?';
  }
  final first = parts.first[0];
  final last = parts.length > 1 ? parts.last[0] : '';
  return (first + last).toUpperCase();
}

DateTime dateOnly(DateTime dateTime) =>
    DateTime(dateTime.year, dateTime.month, dateTime.day);

// Calendar-day arithmetic; adding a 24h Duration drifts across DST changes.
DateTime addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

DateTime atTime(DateTime day, TimeOfDay time) =>
    DateTime(day.year, day.month, day.day, time.hour, time.minute);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// e.g. "9:30 AM", without needing a BuildContext.
String formatClock(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${time.hour < 12 ? 'AM' : 'PM'}';
}

/// e.g. "14 Dec".
String formatDayMonth(DateTime date) => '${date.day} ${monthShort(date)}';

/// Indian digit grouping, e.g. "₹1,23,450".
String formatInr(num amount) {
  final digits = amount.round().abs().toString();
  String grouped;
  if (digits.length <= 3) {
    grouped = digits;
  } else {
    final last3 = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) {
      parts.insert(0, rest);
    }
    grouped = '${parts.join(',')},$last3';
  }
  return '${amount < 0 ? '-' : ''}₹$grouped';
}

/// Compact rupees for chart labels, e.g. "₹12.4k".
String formatInrCompact(num amount) {
  if (amount >= 100000) {
    return '₹${(amount / 100000).toStringAsFixed(1)}L';
  }
  if (amount >= 1000) {
    return '₹${(amount / 1000).toStringAsFixed(amount >= 10000 ? 0 : 1)}k';
  }
  return '₹${amount.round()}';
}

/// Whole calendar days from [from] to [to], safe across DST changes.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
      to.year,
      to.month,
      to.day,
    ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// e.g. "in 25 min", "in 1 hr 5 min", "now".
String countdownLabel(DateTime now, DateTime start) {
  final minutes = start.difference(now).inMinutes;
  if (minutes <= 0) {
    return 'now';
  }
  if (minutes < 60) {
    return 'in $minutes min';
  }
  final rest = minutes % 60;
  return 'in ${minutes ~/ 60} hr${rest == 0 ? '' : ' $rest min'}';
}

/// "Today", "Yesterday", "Tomorrow" or a short date.
String relativeDayLabel(DateTime today, DateTime date) =>
    switch (daysBetween(today, date)) {
      0 => 'Today',
      -1 => 'Yesterday',
      1 => 'Tomorrow',
      _ => formatDate(date),
    };

/// Monday of the week containing [day].
DateTime weekStart(DateTime day) => addDays(dateOnly(day), 1 - day.weekday);
