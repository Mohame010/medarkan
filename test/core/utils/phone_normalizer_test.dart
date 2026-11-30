import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/phone_normalizer.dart';

void main() {
  group('PhoneNormalizer', () {
    test('normalizes standard 11-digit Egyptian numbers starting with 01', () {
      expect(PhoneNormalizer.normalize('01012345678'), '+201012345678');
      expect(PhoneNormalizer.normalize('01112345678'), '+201112345678');
      expect(PhoneNormalizer.normalize('01212345678'), '+201212345678');
      expect(PhoneNormalizer.normalize('01512345678'), '+201512345678');
    });

    test('normalizes numbers with international prefixes', () {
      expect(PhoneNormalizer.normalize('+201012345678'), '+201012345678');
      expect(PhoneNormalizer.normalize('00201012345678'), '+201012345678');
      expect(PhoneNormalizer.normalize('201012345678'), '+201012345678');
    });

    test('normalizes Arabic-Indic digits to ASCII and standard E.164', () {
      expect(PhoneNormalizer.normalize('٠١٠١٢٣٤٥٦٧٨'), '+201012345678');
      expect(PhoneNormalizer.normalize('+٢٠١١١٢٣٤٥٦٧٨'), '+201112345678');
    });

    test('strips spaces, dashes, and parentheses', () {
      expect(PhoneNormalizer.normalize(' 010-1234-5678 '), '+201012345678');
      expect(PhoneNormalizer.normalize('(010) 1234 5678'), '+201012345678');
    });

    test('rejects invalid prefixes or lengths', () {
      expect(PhoneNormalizer.normalize('01312345678'), isNull);
      expect(PhoneNormalizer.normalize('0101234567'), isNull);
      expect(PhoneNormalizer.normalize('010123456789'), isNull);
      expect(PhoneNormalizer.normalize('abcdefghijk'), isNull);
      expect(PhoneNormalizer.normalize(''), isNull);
    });

    test('validateAndNormalize returns ApiResult success or failure', () {
      final success = PhoneNormalizer.validateAndNormalize('01012345678');
      expect(success.isSuccess, isTrue);
      expect(success.dataOrNull, '+201012345678');

      final failure = PhoneNormalizer.validateAndNormalize('12345');
      expect(failure.isFailure, isTrue);
      expect(failure.failureOrNull, isA<InvalidPhoneFailure>());
    });
  });
}
