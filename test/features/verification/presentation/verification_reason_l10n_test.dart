import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations_en.dart';
import 'package:medarkan/features/verification/presentation/utils/verification_reason_l10n.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('reason is shown only for rejected and needs_resubmission', () {
    expect(shouldShowVerificationReason('rejected'), isTrue);
    expect(shouldShowVerificationReason('needs_resubmission'), isTrue);
    expect(shouldShowVerificationReason('pending'), isFalse);
    expect(shouldShowVerificationReason('approved'), isFalse);
    expect(shouldShowVerificationReason('draft'), isFalse);
  });

  test(
    'known reason maps to its message and unknown or null uses fallback',
    () {
      expect(
        verificationReasonMessage(l10n, 'name_mismatch'),
        l10n.verificationReasonNameMismatch,
      );
      expect(
        verificationReasonMessage(l10n, 'unexpected'),
        l10n.verificationReasonFallback,
      );
      expect(
        verificationReasonMessage(l10n, null),
        l10n.verificationReasonFallback,
      );
    },
  );
}
