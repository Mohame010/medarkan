import 'package:flutter/services.dart';

class EgyptianPhoneInputFormatter extends TextInputFormatter {
  static const _arabicDigits = {
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9',
  };

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var value = newValue.text;
    _arabicDigits.forEach((arabic, latin) {
      value = value.replaceAll(arabic, latin);
    });
    value = value.replaceAll(RegExp(r'[^0-9+]'), '');
    if (value.indexOf('+') > 0) value = value.replaceAll('+', '');
    final maxLength = value.startsWith('+') ? 13 : 11;
    if (value.length > maxLength) value = value.substring(0, maxLength);
    return TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }
}
