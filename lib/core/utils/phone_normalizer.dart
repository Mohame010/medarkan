import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';

abstract final class PhoneNormalizer {
  static final RegExp _egyptianMobileRegex = RegExp(
    r'^\+20(10|11|12|15)\d{8}$',
  );

  static const Map<String, String> _arabicIndicDigits = {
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

  static String? normalize(String rawInput) {
    if (rawInput.trim().isEmpty) return null;

    var sanitized = rawInput.trim();
    _arabicIndicDigits.forEach((arabic, latin) {
      sanitized = sanitized.replaceAll(arabic, latin);
    });

    sanitized = sanitized.replaceAll(RegExp(r'[\s\-\(\)]'), '');

    String candidate;
    if (sanitized.startsWith('+20')) {
      candidate = sanitized;
    } else if (sanitized.startsWith('0020')) {
      candidate = '+20${sanitized.substring(4)}';
    } else if (sanitized.startsWith('20') && sanitized.length == 12) {
      candidate = '+20${sanitized.substring(2)}';
    } else if (sanitized.startsWith('01') && sanitized.length == 11) {
      candidate = '+20${sanitized.substring(1)}';
    } else if (sanitized.startsWith('1') && sanitized.length == 10) {
      candidate = '+20$sanitized';
    } else {
      return null;
    }

    if (_egyptianMobileRegex.hasMatch(candidate)) {
      return candidate;
    }

    return null;
  }

  static ApiResult<String> validateAndNormalize(String rawInput) {
    final normalized = normalize(rawInput);
    if (normalized == null) {
      return const ApiResult.failure(InvalidPhoneFailure());
    }
    return ApiResult.success(normalized);
  }
}
