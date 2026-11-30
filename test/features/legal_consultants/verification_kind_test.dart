import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/auth/domain/usecases/get_my_roles_use_case.dart';
import 'package:medarkan/features/home/domain/entities/user_profile.dart';
import 'package:medarkan/features/home/domain/usecases/get_my_profile_use_case.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_syndicate_branches_use_case.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/domain/usecases/get_my_verification_request_use_case.dart';
import 'package:medarkan/features/verification/presentation/cubit/verification_details_cubit.dart';
import 'package:medarkan/features/verification/presentation/cubit/verification_status_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _Request extends Mock implements GetMyVerificationRequestUseCase {}

class _Branches extends Mock implements GetSyndicateBranchesUseCase {}

class _Profile extends Mock implements GetMyProfileUseCase {}

class _Roles extends Mock implements GetMyRolesUseCase {}

void main() {
  test(
    'consultant kind loads the shared details flow without practitioner lookups',
    () async {
      final request = _Request();
      final branches = _Branches();
      final profile = _Profile();
      final roles = _Roles();
      when(() => profile()).thenAnswer(
        (_) async => const ApiResult.success(
          UserProfile(
            id: 'user-id',
            fullName: 'Ahmed Mohamed Ali Hassan',
            verificationStatus: 'unverified',
          ),
        ),
      );
      when(
        () => roles(),
      ).thenAnswer((_) async => const ApiResult.success(['legal_consultant']));
      when(
        () => request(kind: VerificationKind.consultant),
      ).thenAnswer((_) async => const ApiResult.success(null));
      final cubit = VerificationDetailsCubit(
        getRequest: request,
        getBranches: branches,
        getProfile: profile,
        getRoles: roles,
        kind: VerificationKind.consultant,
      );
      addTearDown(cubit.close);

      await cubit.load();

      final state = cubit.state as VerificationDetailsReady;
      expect(state.allowedTypes, const [
        VerificationDocumentType.consultantBar,
      ]);
      verifyNever(branches.call);
    },
  );

  test('renewal becomes available at the inclusive 30-day boundary', () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = today.add(const Duration(days: 30));
    expect(
      VerificationStatusLoaded(
        null,
        credentialExpiresOn: expiry,
      ).renewalAvailable,
      isTrue,
    );
    expect(
      VerificationStatusLoaded(
        null,
        credentialExpiresOn: today.add(const Duration(days: 31)),
      ).renewalAvailable,
      isFalse,
    );
  });
}
