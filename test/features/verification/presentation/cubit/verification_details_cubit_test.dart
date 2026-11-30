import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/auth/domain/usecases/get_my_roles_use_case.dart';
import 'package:medarkan/features/home/domain/entities/user_profile.dart';
import 'package:medarkan/features/home/domain/usecases/get_my_profile_use_case.dart';
import 'package:medarkan/features/lookups/domain/entities/syndicate_branch.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_syndicate_branches_use_case.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/domain/usecases/get_my_verification_request_use_case.dart';
import 'package:medarkan/features/verification/presentation/cubit/verification_details_cubit.dart';
import 'package:mocktail/mocktail.dart';

class MockGetRequest extends Mock implements GetMyVerificationRequestUseCase {}

class MockGetBranches extends Mock implements GetSyndicateBranchesUseCase {}

class MockGetProfile extends Mock implements GetMyProfileUseCase {}

class MockGetRoles extends Mock implements GetMyRolesUseCase {}

void main() {
  late MockGetRequest getRequest;
  late MockGetBranches getBranches;
  late MockGetProfile getProfile;
  late MockGetRoles getRoles;

  const profile = UserProfile(
    id: 'user-id',
    fullName: 'Test User',
    verificationStatus: 'unverified',
  );
  const branches = [SyndicateBranch(id: 1, nameAr: 'القاهرة', nameEn: 'Cairo')];

  setUp(() {
    getRequest = MockGetRequest();
    getBranches = MockGetBranches();
    getProfile = MockGetProfile();
    getRoles = MockGetRoles();
    when(
      () => getProfile(),
    ).thenAnswer((_) async => const ApiResult.success(profile));
    when(
      () => getRequest(),
    ).thenAnswer((_) async => const ApiResult.success(null));
  });

  VerificationDetailsCubit buildCubit() => VerificationDetailsCubit(
    getRequest: getRequest,
    getBranches: getBranches,
    getProfile: getProfile,
    getRoles: getRoles,
  );

  blocTest<VerificationDetailsCubit, VerificationDetailsState>(
    'loads the branch lookup and locks pharmacists to syndicate card',
    setUp: () {
      when(
        () => getRoles(),
      ).thenAnswer((_) async => const ApiResult.success(['pharmacist']));
      when(
        () => getBranches(),
      ).thenAnswer((_) async => const ApiResult.success(branches));
    },
    build: buildCubit,
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      final ready = cubit.state as VerificationDetailsReady;
      expect(ready.allowedTypes, const [
        VerificationDocumentType.syndicateCard,
      ]);
      expect(ready.initialType, VerificationDocumentType.syndicateCard);
      expect(ready.branches, branches);
      verify(() => getBranches()).called(1);
    },
  );

  blocTest<VerificationDetailsCubit, VerificationDetailsState>(
    'allows only the enrollment certificate for interns',
    setUp: () {
      when(
        () => getRoles(),
      ).thenAnswer((_) async => const ApiResult.success(['intern']));
    },
    build: buildCubit,
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      final ready = cubit.state as VerificationDetailsReady;
      expect(ready.allowedTypes, const [
        VerificationDocumentType.enrollmentCertificate,
      ]);
      expect(ready.initialType, VerificationDocumentType.enrollmentCertificate);
      verifyNever(() => getBranches());
    },
  );

  blocTest<VerificationDetailsCubit, VerificationDetailsState>(
    'rejects an owner-only account because Step 5a does not support it',
    setUp: () {
      when(
        () => getRoles(),
      ).thenAnswer((_) async => const ApiResult.success(['pharmacy_owner']));
    },
    build: buildCubit,
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      final failure = cubit.state as VerificationDetailsFailure;
      expect(failure.code, 'wrong_role');
      verifyNever(() => getBranches());
    },
  );

  test('does not advance when the syndicate branch is missing', () async {
    when(
      () => getRoles(),
    ).thenAnswer((_) async => const ApiResult.success(['pharmacist']));
    when(
      () => getBranches(),
    ).thenAnswer((_) async => const ApiResult.success(branches));
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.load();

    final document = VerificationDocument(
      type: VerificationDocumentType.syndicateCard,
      registrationNumber: '12345',
      branchId: null,
      claimedExpiryDate: DateTime(2027),
      claimedExpiryYear: null,
    );
    await cubit.submit(document: document, consent: true);

    final state = cubit.state as VerificationDetailsReady;
    expect(state.branchError, 'validationRequiredField');
  });

  test('passes validated details forward without creating a code', () async {
    when(
      () => getRoles(),
    ).thenAnswer((_) async => const ApiResult.success(['pharmacist']));
    when(
      () => getBranches(),
    ).thenAnswer((_) async => const ApiResult.success(branches));
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.load();

    final document = VerificationDocument(
      type: VerificationDocumentType.syndicateCard,
      registrationNumber: '12345',
      branchId: 1,
      claimedExpiryDate: DateTime(2027),
      claimedExpiryYear: null,
    );
    await cubit.submit(document: document, consent: true);

    expect((cubit.state as VerificationDetailsSuccess).document, document);
  });
}
