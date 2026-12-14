import 'package:intl/intl.dart';

/// Date formatting extensions.
extension DateExtensions on DateTime {
  /// Formats as `YYYY-MM-DD` for Firestore storage.
  String toFirestoreDate() => DateFormat('yyyy-MM-dd').format(this);

  /// Formats as a readable date like `June, 9th`.
  String toReadableDate() => DateFormat('MMMM, d').format(this);

  /// Formats as `dd/MM/yyyy` for display.
  String toDisplayDate() => DateFormat('dd/MM/yyyy').format(this);
}

/// Returns true if the given [yyyyMmDd] + [timeSlot] (`HH:mm`) is already
/// at or before [now] (defaults to `DateTime.now()`).
bool isTimeSlotInPast(
  String yyyyMmDd,
  String timeSlot, {
  DateTime? now,
}) {
  final date = DateTime.tryParse(yyyyMmDd);
  final parts = timeSlot.split(':');
  if (date == null || parts.length != 2) return false;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return false;

  final current = now ?? DateTime.now();
  final slotStart = DateTime(date.year, date.month, date.day, hour, minute);
  return !slotStart.isAfter(current);
}

/// Returns today's `yyyy-MM-dd` if at least one slot in [dailySlots] is still
/// upcoming today; otherwise returns tomorrow's `yyyy-MM-dd`.
String defaultBookableDate(
  List<String> dailySlots, {
  DateTime? now,
}) {
  final current = now ?? DateTime.now();
  final today = DateTime(current.year, current.month, current.day);
  final todayStr = today.toFirestoreDate();
  final hasUpcomingToday = dailySlots.any(
    (slot) => !isTimeSlotInPast(todayStr, slot, now: current),
  );
  return hasUpcomingToday
      ? todayStr
      : today.add(const Duration(days: 1)).toFirestoreDate();
}
