import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_claim.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_decision.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/domain/usecases/claim_admin_verification_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/decide_admin_verification_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/download_admin_evidence_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/release_admin_verification_use_case.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_state.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_evidence_holder.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_syndicate_branches_use_case.dart';
import 'package:mocktail/mocktail.dart';

class MockClaim extends Mock implements ClaimAdminVerificationUseCase {}

class MockRelease extends Mock implements ReleaseAdminVerificationUseCase {}

class MockDecide extends Mock implements DecideAdminVerificationUseCase {}

class MockDownload extends Mock implements DownloadAdminEvidenceUseCase {}

class MockGetBranches extends Mock implements GetSyndicateBranchesUseCase {}

const requestId = '550e8400-e29b-41d4-a716-446655440000';
final claim = AdminClaim(
  requestId: requestId,
  userId: '650e8400-e29b-41d4-a716-446655440000',
  kind: 'pharmacist',
  documentType: 'syndicate_card',
  submittedAt: DateTime.utc(2026, 10, 16),
  submittedFullName: 'Private Applicant',
  registrationNumber: '12345',
  branchId: 1,
  claimedExpiryDate: null,
  challengeCode: '123456',
  uploadBatchId: '750e8400-e29b-41d4-a716-446655440000',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockClaim claimRequest;
  late MockRelease release;
  late MockDecide decide;
  late MockDownload download;
  late MockGetBranches getBranches;
  late AdminEvidenceHolder evidence;
  late DateTime now;

  setUpAll(() {
    registerFallbackValue(claim);
    registerFallbackValue(AdminDecision.approve);
    registerFallbackValue(AdminEvidenceSlot.selfie);
  });

  setUp(() {
    claimRequest = MockClaim();
    release = MockRelease();
    decide = MockDecide();
    download = MockDownload();
    getBranches = MockGetBranches();
    evidence = AdminEvidenceHolder();
    now = DateTime.utc(2026, 10, 16, 12);
    when(
      () => release(any()),
    ).thenAnswer((_) async => const ApiResult.success(null));
  });

  AdminReviewCubit buildCubit() => AdminReviewCubit(
    requestId: requestId,
    claim: claimRequest,
    release: release,
    decide: decide,
    download: download,
    getBranches: getBranches,
    evidenceHolder: evidence,
    now: () => now,
  );

  test('cannot_review_own is a visible conflict state', () async {
    when(() => claimRequest(requestId)).thenAnswer(
      (_) async => const ApiResult.failure(
        ServerFailure(message: 'redacted', code: 'cannot_review_own'),
      ),
    );
    final cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.load();

    expect(cubit.state.phase, AdminReviewPhase.conflict);
    expect(cubit.state.errorCode, 'cannot_review_own');
    expect(cubit.state.toString(), isNot(contains('Private Applicant')));
  });

  test(
    'lease lapse clears evidence and requires an explicit continue',
    () async {
      when(
        () => claimRequest(requestId),
      ).thenAnswer((_) async => ApiResult.success(claim));
      when(
        () => getBranches(),
      ).thenAnswer((_) async => const ApiResult.success([]));
      when(
        () => download(
          claim: any(named: 'claim'),
          slot: any(named: 'slot'),
        ),
      ).thenAnswer((_) async => ApiResult.success(Uint8List.fromList([1])));
      final cubit = buildCubit();
      addTearDown(cubit.close);

      await cubit.load();
      expect(evidence.isEmpty, isFalse);
      now = now.add(const Duration(minutes: 19, seconds: 31));
      await cubit.checkLease();

      expect(cubit.state.phase, AdminReviewPhase.expired);
      expect(cubit.state.evidenceStatus, isEmpty);
      expect(evidence.isEmpty, isTrue);
      verify(() => claimRequest(requestId)).called(1);
    },
  );

  test(
    'server invalid_state wins and clears evidence after a decision',
    () async {
      when(
        () => claimRequest(requestId),
      ).thenAnswer((_) async => ApiResult.success(claim));
      when(
        () => getBranches(),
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
          decision: AdminDecision.approve,
          reason: null,
        ),
      ).thenAnswer(
        (_) async => const ApiResult.failure(
          ServerFailure(message: 'redacted', code: 'invalid_state'),
        ),
      );
      final cubit = buildCubit();
      addTearDown(cubit.close);

      await cubit.load();
      for (var index = 0; index < 5; index++) {
        cubit.setCheck(index, true);
      }
      await cubit.decide(AdminDecision.approve, null);

      expect(cubit.state.phase, AdminReviewPhase.expired);
      expect(cubit.state.errorCode, 'invalid_state');
      expect(evidence.isEmpty, isTrue);
    },
  );
}
