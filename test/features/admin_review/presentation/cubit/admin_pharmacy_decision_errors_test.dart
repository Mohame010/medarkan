import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_decision.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_claim.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_reason.dart';
import 'package:medarkan/features/admin_review/domain/usecases/claim_admin_pharmacy_verification_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/decide_admin_pharmacy_verification_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/download_admin_pharmacy_evidence_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/release_admin_pharmacy_verification_use_case.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_review_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_state.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_evidence_holder.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_governorates_use_case.dart';
import 'package:mocktail/mocktail.dart';

class MockClaim extends Mock implements ClaimAdminPharmacyVerificationUseCase {}

class MockRelease extends Mock
    implements ReleaseAdminPharmacyVerificationUseCase {}

class MockDecide extends Mock
    implements DecideAdminPharmacyVerificationUseCase {}

class MockDownload extends Mock
    implements DownloadAdminPharmacyEvidenceUseCase {}

class MockGovernorates extends Mock implements GetGovernoratesUseCase {}

const requestId = '550e8400-e29b-41d4-a716-446655440000';
final testClaim = AdminPharmacyClaim(
  requestId: requestId,
  userId: '650e8400-e29b-41d4-a716-446655440000',
  applicantRelation: 'manager',
  applicantIdType: 'national_id',
  submittedAt: DateTime.utc(2026, 10, 16),
  pharmacyName: 'Sensitive name',
  licenseHolderName: 'Sensitive holder',
  managerName: 'Sensitive manager',
  licenseNumber: 'SENSITIVE-LICENSE',
  governorateId: 1,
  governorateNameAr: null,
  governorateNameEn: null,
  address: 'Sensitive address',
  applicantFullName: 'Sensitive applicant',
  challengeCode: 'SECRET',
  uploadBatchId: '750e8400-e29b-41d4-a716-446655440000',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    registerFallbackValue(testClaim);
    registerFallbackValue(AdminEvidenceSlot.idFront);
    registerFallbackValue(AdminDecision.reject);
    registerFallbackValue(AdminReviewReason.other);
  });

  for (final code in [
    'forbidden',
    'request_not_found',
    'cannot_review_own',
    'invalid_decision',
    'invalid_reason',
    'license_taken',
    'not_claimed_by_you',
    'invalid_state',
  ]) {
    test('decision handles $code without sensitive output', () async {
      final claim = MockClaim();
      final release = MockRelease();
      final decide = MockDecide();
      final download = MockDownload();
      final governorates = MockGovernorates();
      when(
        () => claim(requestId),
      ).thenAnswer((_) async => ApiResult.success(testClaim));
      when(
        () => release(any()),
      ).thenAnswer((_) async => const ApiResult.success(null));
      when(
        () => governorates(),
      ).thenAnswer((_) async => const ApiResult.success([]));
      when(
        () => download(
          claim: any(named: 'claim'),
          slot: any(named: 'slot'),
        ),
      ).thenAnswer((_) async => ApiResult.success(Uint8List.fromList([1])));
      when(
        () => decide(
          requestId: requestId,
          decision: AdminDecision.reject,
          reason: AdminReviewReason.other,
        ),
      ).thenAnswer(
        (_) async =>
            ApiResult.failure(ServerFailure(message: 'redacted', code: code)),
      );
      final cubit = AdminPharmacyReviewCubit(
        requestId: requestId,
        claim: claim,
        release: release,
        decide: decide,
        download: download,
        getGovernorates: governorates,
        evidenceHolder: AdminEvidenceHolder(),
      );
      await cubit.load();
      await cubit.decide(AdminDecision.reject, AdminReviewReason.other);

      final leaseError =
          code == 'not_claimed_by_you' || code == 'invalid_state';
      expect(
        cubit.state.phase,
        leaseError ? AdminReviewPhase.expired : AdminReviewPhase.ready,
      );
      expect(cubit.state.errorCode, code);
      expect(cubit.state.toString(), isNot(contains('SENSITIVE-LICENSE')));
      expect(cubit.state.toString(), isNot(contains('Sensitive address')));
      await cubit.close();
    });
  }
}
