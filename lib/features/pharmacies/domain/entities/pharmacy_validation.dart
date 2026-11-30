abstract final class PharmacyValidation {
  static String normalizeDigits(String value) => value
      .replaceAllMapped(RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 1632}')
      .replaceAllMapped(
        RegExp('[۰-۹]'),
        (m) => '${m[0]!.codeUnitAt(0) - 1776}',
      );

  static String normalizeLicense(String value) =>
      normalizeDigits(value).replaceAll(RegExp(r'\s+'), '').toUpperCase();

  static String? pharmacyName(String value) {
    final cleaned = value.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.length < 2 ||
        cleaned.length > 150 ||
        !RegExp(r'[A-Za-z0-9\u0621-\u065F\u0670-\u06D5]').hasMatch(cleaned)) {
      return 'invalid_name';
    }
    return null;
  }

  static String? personalName(String value) {
    final cleaned = value.trim().replaceAll(RegExp(r'\s+'), ' ');
    final parts = cleaned.split(' ').where((part) => part.isNotEmpty);
    if (cleaned.length < 5 ||
        cleaned.length > 150 ||
        parts.length < 3 ||
        !RegExp(
          r"^[A-Za-z\u0621-\u065F\u0670-\u06D5 .'-]+$",
        ).hasMatch(cleaned) ||
        RegExp(r'[0-9]').hasMatch(cleaned)) {
      return 'invalid_name';
    }
    return null;
  }

  static String? license(String value) {
    final normalized = normalizeLicense(value);
    if (normalized.length < 2 ||
        normalized.length > 50 ||
        !RegExp(
          r'^[A-Z0-9\u0621-\u065F\u0670-\u06D5/-]+$',
        ).hasMatch(normalized)) {
      return 'invalid_license';
    }
    return null;
  }

  static String? address(String value) {
    final cleaned = value.trim().replaceAll(RegExp(r'\s+'), ' ');
    return cleaned.length < 10 || cleaned.length > 300
        ? 'invalid_address'
        : null;
  }
}
