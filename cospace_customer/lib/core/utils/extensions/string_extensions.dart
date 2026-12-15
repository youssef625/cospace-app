extension StringExtensions on String {
  String get capitalize =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  bool get isValidEmail => RegExp(
        r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
      ).hasMatch(this);

  bool get isValidPassword => length >= 6;

  bool get isValidPhone {
    final digits = replaceAll(RegExp(r'\D'), '');
    return digits.length >= 8 && digits.length <= 15;
  }
}
