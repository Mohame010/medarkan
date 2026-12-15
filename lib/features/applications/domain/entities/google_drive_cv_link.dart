abstract final class GoogleDriveCvLink {
  static final RegExp _pattern = RegExp(
    r'^https://drive[.]google[.]com/file/d/[A-Za-z0-9_-]{10,100}/view([?]usp=sharing)?$',
  );

  static bool isValid(String? value) {
    if (value == null || value.trim().isEmpty) return true;
    final normalized = value.trim();
    return normalized.length <= 300 && _pattern.hasMatch(normalized);
  }
}
