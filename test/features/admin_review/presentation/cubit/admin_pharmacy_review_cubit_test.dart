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

class MockClaimPharmacy extends Mock
    implements ClaimAdminPharmacyVerificationUseCase {}

class MockReleasePharmacy extends Mock
    implements ReleaseAdminPharmacyVerificationUseCase {}

class MockDecidePharmacy extends Mock
    implements DecideAdminPharmacyVerificationUseCase {}

class MockDownloadPharmacy extends Mock
    implements DownloadAdminPharmacyEvidenceUseCase {}

class MockGetGovernorates extends Mock implements GetGovernoratesUseCase {}

const requestId = '550e8400-e29b-41d4-a716-446655440000';

AdminPharmacyClaim claim({String relation = 'manager'}) => AdminPharmacyClaim(
  requestId: requestId,
  userId: '650e8400-e29b-41d4-a716-446655440000',
  applicantRelation: relation,
  applicantIdType: 'national_id',
  submittedAt: DateTime.utc(2026, 10, 16),
  pharmacyName: 'Private pharmacy',
  licenseHolderName: 'Private holder',
  managerName: 'Private manager',
  licenseNumber: 'PRIVATE-123',
  governorateId: 1,
  governorateNameAr: null,
  governorateNameEn: null,
  address: 'Private address',
  applicantFullName: 'Private applicant',
  challengeCode: 'PRIVATE',
  uploadBatchId: '750e8400-e29b-41d4-a716-446655440000',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MockClaimPharmacy claimUseCase;
  late MockReleasePharmacy release;
  late MockDecidePharmacy decide;
  late MockDownloadPharmacy download;
  late MockGetGovernorates getGovernorates;
  late AdminEvidenceHolder evidence;
  late DateTime now;

  setUpAll(() {
    registerFallbackValue(claim());
    registerFallbackValue(AdminDecision.approve);
    registerFallbackValue(AdminEvidenceSlot.idFront);
  });

  setUp(() {
    claimUseCase = MockClaimPharmacy();
    release = MockReleasePharmacy();
    decide = MockDecidePharmacy();
    download = MockDownloadPharmacy();
    getGovernorates = MockGetGovernorates();
    evidence = AdminEvidenceHolder();
    now = DateTime.utc(2026, 10, 16, 12);
    when(
      () => release(any()),
    ).thenAnswer((_) async => const ApiResult.success(null));
    when(
      () => getGovernorates(),
    ).thenAnswer((_) async => const ApiResult.success([]));
  });

  AdminPharmacyReviewCubit buildCubit() => AdminPharmacyReviewCubit(
    requestId: requestId,
    claim: claimUseCase,
    release: release,
    decide: decide,
    download: download,
    getGovernorates: getGovernorates,
    evidenceHolder: evidence,
    now: () => now,
  );

  void stubSuccess({String relation = 'manager'}) {
    when(
      () => claimUseCase(requestId),
    ).thenAnswer((_) async => ApiResult.success(claim(relation: relation)));
    when(
      () => download(
        claim: any(named: 'claim'),
        slot: any(named: 'slot'),
      ),
    ).thenAnswer((_) async => ApiResult.success(Uint8List.fromList([1])));
  }

  for (final code in ['already_claimed', 'cannot_review_own']) {
    test('$code becomes a conflict without sensitive state text', () async {
      when(() => claimUseCase(requestId)).thenAnswer(
        (_) async =>
            ApiResult.failure(ServerFailure(message: 'redacted', code: code)),
      );
      final cubit = buildCubit();
      addTearDown(cubit.close);
      await cubit.load();

      expect(cubit.state.phase, AdminReviewPhase.conflict);
      expect(cubit.state.errorCode, code);
      expect(cubit.state.toString(), isNot(contains('Private pharmacy')));
      expect(cubit.state.toString(), isNot(contains('PRIVATE-123')));
      expect(cubit.state.toString(), isNot(contains('Private address')));
    });
  }

  test('uses four slots normally and five for lessee_partner', () async {
    for (final entry in {'manager': 4, 'lessee_partner': 5}.entries) {
      reset(claimUseCase);
      reset(download);
      stubSuccess(relation: entry.key);
      final cubit = buildCubit();
      await cubit.load();
      expect(cubit.state.evidenceStatus.length, entry.value);
      expect(
        cubit.state.evidenceStatus.containsKey(AdminEvidenceSlot.authorization),
        entry.key == 'lessee_partner',
      );
      await cubit.close();
    }
  });

  test('lease lapse clears evidence and does not claim silently', () async {
    stubSuccess();
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.load();
    expect(evidence.isEmpty, isFalse);

    now = now.add(const Duration(minutes: 19, seconds: 31));
    await cubit.checkLease();

    expect(cubit.state.phase, AdminReviewPhase.expired);
    expect(evidence.isEmpty, isTrue);
    verify(() => claimUseCase(requestId)).called(1);
  });

  test('a failed image can be retried independently', () async {
    stubSuccess();
    var attempts = 0;
    when(
      () => download(
        claim: any(named: 'claim'),
        slot: AdminEvidenceSlot.idFront,
      ),
    ).thenAnswer((_) async {
      attempts++;
      return attempts == 1
          ? const ApiResult.failure(NetworkFailure(code: 'network'))
          : ApiResult.success(Uint8List.fromList([2]));
    });
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.load();
    expect(
      cubit.state.evidenceStatus[AdminEvidenceSlot.idFront],
      AdminEvidenceStatus.failed,
    );

    await cubit.loadEvidence(AdminEvidenceSlot.idFront);
    expect(
      cubit.state.evidenceStatus[AdminEvidenceSlot.idFront],
      AdminEvidenceStatus.ready,
    );
    expect(attempts, 2);
  });

  test('approval is gated by all five checklist items', () async {
    stubSuccess();
    when(
      () => decide(
        requestId: requestId,
        decision: AdminDecision.approve,
        reason: null,
      ),
    ).thenAnswer((_) async => const ApiResult.success(null));
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.load();

    await cubit.decide(AdminDecision.approve, null);
    verifyNever(
      () => decide(
        requestId: any(named: 'requestId'),
        decision: any(named: 'decision'),
        reason: any(named: 'reason'),
      ),
    );
    for (var index = 0; index < 5; index++) {
      cubit.setCheck(index, true);
    }
    await cubit.decide(AdminDecision.approve, null);
    verify(
      () => decide(
        requestId: requestId,
        decision: AdminDecision.approve,
        reason: null,
      ),
    ).called(1);
    expect(evidence.isEmpty, isTrue);
  });

  test('server lease errors override the local clock', () async {
    stubSuccess();
    when(
      () => decide(
        requestId: requestId,
        decision: AdminDecision.reject,
        reason: AdminReviewReason.licenseMismatch,
      ),
    ).thenAnswer(
      (_) async => const ApiResult.failure(
        ServerFailure(message: 'redacted', code: 'not_claimed_by_you'),
      ),
    );
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.load();
    await cubit.decide(AdminDecision.reject, AdminReviewReason.licenseMismatch);

    expect(cubit.state.phase, AdminReviewPhase.expired);
    expect(cubit.state.errorCode, 'not_claimed_by_you');
    expect(evidence.isEmpty, isTrue);
  });

  test('close releases the claim and clears evidence', () async {
    stubSuccess();
    final cubit = buildCubit();
    await cubit.load();
    await cubit.close();

    verify(() => release(requestId)).called(1);
    expect(evidence.isEmpty, isTrue);
  });
}
