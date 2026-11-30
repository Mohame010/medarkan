import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';

void main() {
  test('only syndicate card requires registration and branch details', () {
    expect(
      VerificationDocumentType.syndicateCard.requiresSyndicateDetails,
      isTrue,
    );
    expect(
      VerificationDocumentType.internCard.requiresSyndicateDetails,
      isFalse,
    );
    expect(
      VerificationDocumentType.enrollmentCertificate.requiresSyndicateDetails,
      isFalse,
    );
  });
}
