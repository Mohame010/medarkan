import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/verification/verification_upload_path.dart';
import 'package:medarkan/features/admin_review/data/models/admin_pharmacy_claim_model.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';

void main() {
  const userId = '650e8400-e29b-41d4-a716-446655440000';
  const batchId = '750e8400-e29b-41d4-a716-446655440000';

  test('parses the submitted snapshot and builds only canonical paths', () {
    final claim = AdminPharmacyClaimModel.fromMap({
      'request_id': '550e8400-e29b-41d4-a716-446655440000',
      'user_id': userId,
      'applicant_relation': 'lessee_partner',
      'applicant_id_type': 'national_id',
      'applicant_full_name': 'Applicant',
      'submitted_at': '2026-10-16T10:00:00Z',
      'challenge_code': 'ABC123',
      'upload_batch_id': batchId,
      'submitted_data': {
        'pharmacy_name': 'Pharmacy',
        'license_holder_name': 'Holder',
        'manager_name': 'Manager',
        'license_number': '12345',
        'governorate_id': '1',
        'address': 'Private address',
        'applicant_full_name': 'Applicant',
      },
    });

    for (final slot in AdminEvidenceSlotData.forPharmacyRelation(
      claim.applicantRelation,
    )) {
      expect(
        buildVerificationUploadPath(
          userId: claim.userId,
          uploadBatchId: claim.uploadBatchId,
          fileName: slot.fileName,
        ),
        '$userId/$batchId/${slot.fileName}',
      );
    }
  });

  test('rejects user and batch identifiers not supplied as UUIDs', () {
    expect(
      () => buildVerificationUploadPath(
        userId: 'not-a-user',
        uploadBatchId: batchId,
        fileName: AdminEvidenceSlot.license.fileName,
      ),
      throwsFormatException,
    );
  });
}
