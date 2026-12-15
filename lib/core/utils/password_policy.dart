abstract final class PasswordPolicy {
  static bool isValid(String value) =>
      value.length >= 8 && value.length <= 72 &&
      !RegExp(r'[\x00-\x1F\x7F]').hasMatch(value);
}
