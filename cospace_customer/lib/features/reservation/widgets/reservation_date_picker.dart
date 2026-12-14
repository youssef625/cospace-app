import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cospace_customer/core/constants/app_fonts.dart';
import 'package:cospace_customer/core/utils/extensions/context_extensions.dart';
import 'package:cospace_customer/core/utils/extensions/date_extensions.dart';

/// Date picker pill matching Figure 4 (elevated white rounded pill, e.g. `June, 9th`).
class ReservationDatePicker extends StatelessWidget {
  const ReservationDatePicker({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
  });

  final String? selectedDate;
  final ValueChanged<String> onDateSelected;

  Future<void> _openPicker(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastDate = today.add(const Duration(days: 90));

    final parsed =
        selectedDate != null ? DateTime.tryParse(selectedDate!) : null;
    DateTime initialDate = parsed == null
        ? today
        : DateTime(parsed.year, parsed.month, parsed.day);
    if (initialDate.isBefore(today)) {
      initialDate = today;
    } else if (initialDate.isAfter(lastDate)) {
      initialDate = lastDate;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: lastDate,
    );
    if (picked != null) {
      onDateSelected(picked.toFirestoreDate());
    }
  }

  static const List<String> _englishMonths = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  /// Formats `yyyy-MM-dd` as `June, 9th` in English or localized month/day otherwise.
  static String formatDate(String yyyyMmDd, String locale) {
    try {
      final dt = DateTime.parse(yyyyMmDd);
      if (locale.startsWith('en')) {
        return '${_englishMonths[dt.month - 1]}, ${_ordinal(dt.day)}';
      }
      try {
        return DateFormat('MMMM، d', locale).format(dt);
      } catch (_) {
        return DateFormat('MMMM, d').format(dt);
      }
    } catch (_) {
      return yyyyMmDd;
    }
  }

  static String _ordinal(int day) {
    if (day >= 11 && day <= 13) return '${day}th';
    switch (day % 10) {
      case 1:
        return '${day}st';
      case 2:
        return '${day}nd';
      case 3:
        return '${day}rd';
      default:
        return '${day}th';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localeName = Localizations.localeOf(context).languageCode;
    final displayText = selectedDate != null
        ? formatDate(selectedDate!, localeName)
        : context.l10n.selectDate;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: isDark
            ? Border.all(
                color: context.colorScheme.outline.withValues(alpha: 0.35),
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.10),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => _openPicker(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Text(
              displayText,
              style: TextStyle(
                fontSize: AppFonts.bodyMedium,
                fontWeight: AppFonts.semiBold,
                color: context.colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
