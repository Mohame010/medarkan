import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations_en.dart';
import 'package:medarkan/features/registration/presentation/utils/legal_registration_l10n.dart';

void main() {
  test('every stable consultant registration server code is localized', () {
    final l10n = AppLocalizationsEn();
    const codes = [
      'unauthorized',
      'profile_missing',
      'already_registered',
      'invalid_name',
      'invalid_bar_number',
      'unknown_reference',
      'invalid_bar_grade',
      'invalid_year',
      'invalid_specialties',
      'invalid_bio',
      'contact_info_not_allowed',
      'invalid_rate',
      'consent_required',
      'wrong_role',
    ];
    for (final code in codes) {
      final message = legalRegistrationErrorMessage(l10n, code);
      expect(message, isNotNull, reason: code);
      expect(message, isNot(equals(code)), reason: code);
    }
    expect(legalRegistrationErrorMessage(l10n, 'future_code'), isNull);
  });
}
