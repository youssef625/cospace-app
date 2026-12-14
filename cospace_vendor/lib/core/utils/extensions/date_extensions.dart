import 'package:intl/intl.dart';

/// Extension on [DateTime] for consistent date formatting across the app.
extension DateExtensions on DateTime {
  /// Format as YYYY-MM-DD for Firestore queries.
  String toFirestoreDate() => DateFormat('yyyy-MM-dd').format(this);

  /// Format as readable date, e.g. "June 9, 2026" or Arabic equivalent.
  String toReadableDate([String? locale]) =>
      DateFormat.yMMMMd(locale).format(this);

  /// Format as short date and time.
  String toShortDateTime([String? locale]) =>
      DateFormat.yMd(locale).add_jm().format(this);
}
