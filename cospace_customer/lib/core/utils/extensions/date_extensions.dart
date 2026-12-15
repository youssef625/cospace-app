import 'package:intl/intl.dart';

extension DateExtensions on DateTime {
  String toFirestoreDate() => DateFormat('yyyy-MM-dd').format(this);

  String toReadableDate() => DateFormat('MMMM, d').format(this);

  String toDisplayDate() => DateFormat('dd/MM/yyyy').format(this);
}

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
