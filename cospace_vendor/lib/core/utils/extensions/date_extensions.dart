import 'package:intl/intl.dart';

extension DateExtensions on DateTime {
  String toFirestoreDate() => DateFormat('yyyy-MM-dd').format(this);

  String toReadableDate([String? locale]) =>
      DateFormat.yMMMMd(locale).format(this);

  String toShortDateTime([String? locale]) =>
      DateFormat.yMd(locale).add_jm().format(this);
}
