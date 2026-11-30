import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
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
final claim = AdminPharmacyClaim(
  requestId: requestId,
  userId: '650e8400-e29b-41d4-a716-446655440000',
  applicantRelation: 'manager',
  applicantIdType: 'national_id',
  submittedAt: DateTime.utc(2026, 10, 16),
  pharmacyName: 'Private',
  licenseHolderName: 'Private',
  managerName: 'Private',
  licenseNumber: 'Private',
  governorateId: 1,
  governorateNameAr: null,
  governorateNameEn: null,
  address: 'Private',
  applicantFullName: 'Private',
  challengeCode: 'Private',
  uploadBatchId: '750e8400-e29b-41d4-a716-446655440000',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    registerFallbackValue(claim);
    registerFallbackValue(AdminEvidenceSlot.idFront);
    registerFallbackValue(AdminDecision.reject);
    registerFallbackValue(AdminReviewReason.other);
  });

  for (final decision in [
    AdminDecision.reject,
    AdminDecision.needsResubmission,
  ]) {
    test('$decision requires a reason and completes with one', () async {
      final claimUseCase = MockClaim();
      final release = MockRelease();
      final decide = MockDecide();
      final download = MockDownload();
      final governorates = MockGovernorates();
      when(
        () => claimUseCase(requestId),
      ).thenAnswer((_) async => ApiResult.success(claim));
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
          decision: decision,
          reason: AdminReviewReason.other,
        ),
      ).thenAnswer((_) async => const ApiResult.success(null));
      final holder = AdminEvidenceHolder();
      final cubit = AdminPharmacyReviewCubit(
        requestId: requestId,
        claim: claimUseCase,
        release: release,
        decide: decide,
        download: download,
        getGovernorates: governorates,
        evidenceHolder: holder,
      );
      await cubit.load();

      await cubit.decide(decision, null);
      verifyNever(
        () => decide(
          requestId: any(named: 'requestId'),
          decision: any(named: 'decision'),
          reason: any(named: 'reason'),
        ),
      );
      await cubit.decide(decision, AdminReviewReason.other);

      expect(cubit.state.phase, AdminReviewPhase.completed);
      expect(holder.isEmpty, isTrue);
      await cubit.close();
    });
  }
}
