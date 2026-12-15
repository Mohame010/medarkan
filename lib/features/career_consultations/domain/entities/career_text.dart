abstract final class CareerText {
  static final RegExp _allowed = RegExp(r'^[A-Za-z0-9ء-ي،؛.!?():/%+ -]+$');

  static bool valid(String value, {required int min, required int max}) {
    final text = value.trim();
    return text.length >= min && text.length <= max && _allowed.hasMatch(text);
  }
}
