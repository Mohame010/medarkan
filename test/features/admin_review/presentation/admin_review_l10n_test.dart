import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/l10n/generated/app_localizations.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_reason.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_review_l10n.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  test('maps every pharmacy reason code and falls back safely', () {
    const expected = {
      'applicant_mismatch': AdminReviewReason.applicantMismatch,
      'license_mismatch': AdminReviewReason.licenseMismatch,
      'facade_mismatch': AdminReviewReason.facadeMismatch,
      'code_invalid': AdminReviewReason.codeInvalid,
      'document_unreadable': AdminReviewReason.documentUnreadable,
      'document_suspicious': AdminReviewReason.documentSuspicious,
      'authorization_missing': AdminReviewReason.authorizationMissing,
      'other': AdminReviewReason.other,
    };

    for (final entry in expected.entries) {
      expect(AdminReviewReasonCode.fromCode(entry.key), entry.value);
      expect(
        adminReasonCodeLabel(l10n, entry.key),
        adminReasonLabel(l10n, entry.value),
      );
    }
    expect(adminReasonCodeLabel(l10n, 'unknown'), l10n.adminReasonOther);
  });

  test('maps every documented admin error without exposing its code', () {
    const codes = [
      'forbidden',
      'request_not_found',
      'invalid_state',
      'already_claimed',
      'not_claimed_by_you',
      'cannot_review_own',
      'invalid_decision',
      'invalid_reason',
      'license_taken',
    ];
    for (final code in codes) {
      final message = adminErrorMessage(l10n, code);
      expect(message, isNotEmpty);
      expect(message, isNot(equals(code)));
    }
    expect(
      adminErrorMessage(l10n, 'license_taken'),
      contains('license mismatch'),
    );
    expect(
      adminErrorMessage(l10n, 'unknown_backend_value'),
      l10n.adminErrorGeneric,
    );
  });
}
