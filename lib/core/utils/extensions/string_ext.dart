/// Reusable string helpers.
extension StringExt on String {
  bool get isBlank => trim().isEmpty;

  bool get isValidEmail {
    final regex = RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,4}$');
    return regex.hasMatch(trim());
  }

  String get capitalized {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
