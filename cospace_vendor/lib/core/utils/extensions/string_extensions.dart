/// Convenient extensions on [String].
extension StringExtensions on String {
  /// Capitalize the first letter of the string.
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Whether the string is a valid non-empty text.
  bool get isNotNullNorEmpty => trim().isNotEmpty;
}
