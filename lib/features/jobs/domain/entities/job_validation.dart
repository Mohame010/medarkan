enum JobFieldError {
  title,
  description,
  area,
  contactInfo,
  salary,
  salaryPeriod,
}

abstract final class JobValidation {
  static const int titleMaxLength = 100;
  static const int descriptionMinLength = 20;
  static const int descriptionMaxLength = 2000;
  static const int areaMaxLength = 80;
  static const int salaryMaxLength = 7;

  static final RegExp _control = RegExp(r'[\x00-\x1F\x7F-\x9F]');
  static final RegExp _digitRun = RegExp(r'[0-9]{8,}');
  static final RegExp _descriptionDigitRun = RegExp(r'[0-9]{4,}');
  static final RegExp _mobile = RegExp(r'(\+?20|0020|0)?1[0125][0-9]{8}');
  static final RegExp _handle = RegExp(r'@[a-zA-Z0-9_]{2,}');

  static JobFieldError? validateTitle(String value) {
    final clean = value.trim();
    if (_control.hasMatch(value) ||
        clean.length < 5 ||
        clean.length > titleMaxLength) {
      return JobFieldError.title;
    }
    return containsContactInfo(clean) ? JobFieldError.contactInfo : null;
  }

  static JobFieldError? validateDescription(String value) {
    final clean = value.trim();
    if (clean.isEmpty) return null;
    final normalized = _normalizeDigits(clean);
    if (_control.hasMatch(value) ||
        _descriptionDigitRun.hasMatch(normalized) ||
        clean.length < descriptionMinLength ||
        clean.length > descriptionMaxLength) {
      return JobFieldError.description;
    }
    return containsContactInfo(clean) ? JobFieldError.contactInfo : null;
  }

  static JobFieldError? validateArea(String value) {
    final clean = value.trim();
    if (clean.isEmpty) return null;
    if (_control.hasMatch(value) ||
        clean.length < 2 ||
        clean.length > areaMaxLength) {
      return JobFieldError.area;
    }
    return containsContactInfo(clean) ? JobFieldError.contactInfo : null;
  }

  static JobFieldError? validateSalary({
    required int? minimumPiasters,
    required int? maximumPiasters,
    required String? period,
  }) {
    final hasSalary = minimumPiasters != null || maximumPiasters != null;
    if (!hasSalary) return period == null ? null : JobFieldError.salary;
    if (period != 'month' && period != 'shift') {
      return JobFieldError.salaryPeriod;
    }
    if ((minimumPiasters != null &&
            (minimumPiasters < 1 || minimumPiasters > 100000000)) ||
        (maximumPiasters != null &&
            (maximumPiasters < 1 || maximumPiasters > 100000000)) ||
        (minimumPiasters != null &&
            maximumPiasters != null &&
            minimumPiasters > maximumPiasters)) {
      return JobFieldError.salary;
    }
    return null;
  }

  static int? egpToPiasters(String value) {
    final normalized = _normalizeDigits(value).trim();
    if (normalized.isEmpty) return null;
    final pounds = int.tryParse(normalized);
    if (pounds == null || pounds <= 0 || pounds > 1000000) return null;
    return pounds * 100;
  }

  static String piastersToEgp(int? value) =>
      value == null ? '' : (value ~/ 100).toString();

  static bool containsContactInfo(String value) {
    final normalized = _normalizeDigits(value);
    final compact = normalized.replaceAll(RegExp(r'[\s.()\-]+'), '');
    final lower = normalized.toLowerCase();
    return _digitRun.hasMatch(normalized) ||
        _mobile.hasMatch(compact) ||
        lower.contains('http') ||
        lower.contains('www.') ||
        lower.contains('t.me') ||
        lower.contains('wa.me') ||
        lower.contains('.com') ||
        _handle.hasMatch(normalized);
  }

  static String _normalizeDigits(String value) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    const eastern = '۰۱۲۳۴۵۶۷۸۹';
    final buffer = StringBuffer();
    for (final rune in value.runes) {
      final character = String.fromCharCode(rune);
      final arabicIndex = arabic.indexOf(character);
      final easternIndex = eastern.indexOf(character);
      if (arabicIndex >= 0) {
        buffer.write(arabicIndex);
      } else if (easternIndex >= 0) {
        buffer.write(easternIndex);
      } else {
        buffer.write(character);
      }
    }
    return buffer.toString();
  }
}
