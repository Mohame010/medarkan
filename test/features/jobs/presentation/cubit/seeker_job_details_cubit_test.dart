import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/applications/domain/usecases/applications_use_case.dart';
import 'package:medarkan/features/jobs/domain/usecases/get_seeker_job_details_use_case.dart';
import 'package:medarkan/features/jobs/domain/usecases/saved_jobs_use_case.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_details_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_details_state.dart';
import 'package:mocktail/mocktail.dart';

import '../../job_fixtures.dart';

class _MockGetDetails extends Mock implements GetSeekerJobDetailsUseCase {}

class _MockApplications extends Mock implements ApplicationsUseCase {}

class _MockSavedJobs extends Mock implements SavedJobsUseCase {}

void main() {
  late _MockGetDetails getDetails;
  late _MockApplications applications;
  late _MockSavedJobs savedJobs;

  setUp(() {
    getDetails = _MockGetDetails();
    applications = _MockApplications();
    savedJobs = _MockSavedJobs();
    when(
      () => savedJobs.get(any()),
    ).thenAnswer((_) async => const ApiResult.success(null));
    when(
      () => applications.entitlements(),
    ).thenAnswer((_) async => const ApiResult.success(_entitlements));
    when(
      () => applications.mineForJobs(any()),
    ).thenAnswer((_) async => const ApiResult.success({}));
  });

  SeekerJobDetailsCubit createCubit({double? distanceKm}) =>
      SeekerJobDetailsCubit(
        jobId: _id,
        distanceKm: distanceKm,
        getDetails: getDetails,
        applications: applications,
        savedJobs: savedJobs,
      );

  blocTest<SeekerJobDetailsCubit, SeekerJobDetailsState>(
    'loads details and retains only the list distance',
    build: () {
      when(() => getDetails(_id)).thenAnswer(
        (_) async => ApiResult.success(seekerJobFixture(distanceKm: null)),
      );
      return createCubit(distanceKm: 2.5);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const SeekerJobDetailsState(status: SeekerJobDetailsStatus.loading),
      SeekerJobDetailsState(
        status: SeekerJobDetailsStatus.loaded,
        job: seekerJobFixture(distanceKm: 2.5),
        entitlements: _entitlements,
      ),
    ],
  );

  blocTest<SeekerJobDetailsCubit, SeekerJobDetailsState>(
    'loads an existing application for the job',
    build: () {
      when(() => getDetails(_id)).thenAnswer(
        (_) async => ApiResult.success(seekerJobFixture(distanceKm: null)),
      );
      when(
        () => applications.mineForJobs([_id]),
      ).thenAnswer((_) async => ApiResult.success({_id: _application}));
      return createCubit();
    },
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      expect(cubit.state.application, _application);
      expect(cubit.state.application?.canWithdraw, isTrue);
    },
  );

  blocTest<SeekerJobDetailsCubit, SeekerJobDetailsState>(
    'withdraws the current application and refreshes its status',
    seed: () => SeekerJobDetailsState(
      status: SeekerJobDetailsStatus.loaded,
      job: seekerJobFixture(),
      application: _application,
    ),
    build: () {
      when(
        () => applications.withdraw(_applicationId),
      ).thenAnswer((_) async => const ApiResult.success(null));
      when(() => applications.mineForJobs([_id])).thenAnswer(
        (_) async => ApiResult.success({
          _id: _application.withStatus(
            ApplicationStatuses.withdrawn,
            DateTime.utc(2026, 10, 20),
          ),
        }),
      );
      return createCubit();
    },
    act: (cubit) => cubit.withdraw(),
    verify: (cubit) {
      expect(cubit.state.application?.status, ApplicationStatuses.withdrawn);
      expect(cubit.state.applicationWithdrawn, isTrue);
      expect(cubit.state.isWithdrawing, isFalse);
    },
  );

  blocTest<SeekerJobDetailsCubit, SeekerJobDetailsState>(
    'keeps the submitted state when the post-apply lookup fails',
    seed: () => SeekerJobDetailsState(
      status: SeekerJobDetailsStatus.loaded,
      job: seekerJobFixture(),
      entitlements: _entitlements,
    ),
    build: () {
      when(
        () => applications.apply(
          jobId: _id,
          consentShare: true,
          contactPhone: null,
        ),
      ).thenAnswer((_) async => const ApiResult.success(_applicationId));
      when(() => applications.mineForJobs([_id])).thenAnswer(
        (_) async => const ApiResult.failure(UnknownFailure(code: 'offline')),
      );
      return createCubit();
    },
    act: (cubit) => cubit.apply(),
    verify: (cubit) {
      expect(cubit.state.application?.id, _applicationId);
      expect(cubit.state.application?.status, ApplicationStatuses.submitted);
      expect(cubit.state.applicationSubmitted, isTrue);
      expect(cubit.state.applicationLookupErrorCode, 'offline');
    },
  );

  for (final value in [
    ('job_not_found', SeekerJobDetailsStatus.notFound),
    ('offline', SeekerJobDetailsStatus.offline),
    ('unknown', SeekerJobDetailsStatus.failure),
  ]) {
    blocTest<SeekerJobDetailsCubit, SeekerJobDetailsState>(
      'maps ${value.$1} to ${value.$2.name}',
      build: () {
        when(() => getDetails(_id)).thenAnswer(
          (_) async => ApiResult.failure(
            value.$1 == 'offline'
                ? const NetworkFailure(code: 'offline')
                : VerificationFailure(message: value.$1, code: value.$1),
          ),
        );
        return createCubit();
      },
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        expect(cubit.state.status, value.$2);
        expect(cubit.state.errorCode, value.$1);
      },
    );
  }

  blocTest<SeekerJobDetailsCubit, SeekerJobDetailsState>(
    'cache-first: emits cached job immediately, then updates with fresh details',
    build: () {
      final cachedJob = seekerJobFixture(description: 'Cached description');
      final freshJob = seekerJobFixture(description: 'Fresh description');
      when(
        () => savedJobs.get(_id),
      ).thenAnswer((_) async => ApiResult.success(cachedJob));
      when(() => getDetails(_id)).thenAnswer(
        (_) async => ApiResult.success(freshJob),
      );
      return createCubit();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      SeekerJobDetailsState(
        status: SeekerJobDetailsStatus.loaded,
        job: seekerJobFixture(
          description: 'Cached description',
          distanceKm: null,
        ),
      ),
      SeekerJobDetailsState(
        status: SeekerJobDetailsStatus.loaded,
        job: seekerJobFixture(
          description: 'Fresh description',
          distanceKm: null,
        ),
        entitlements: _entitlements,
      ),
    ],
  );
}

const _id = '00000000-0000-4000-8000-000000000002';
const _applicationId = '00000000-0000-4000-8000-000000000003';
final _application = MyApplication(
  id: _applicationId,
  jobId: _id,
  status: ApplicationStatuses.submitted,
  jobTitle: 'Community pharmacist',
  pharmacyName: 'Test Pharmacy',
  governorateNameAr: 'القاهرة',
  governorateNameEn: 'Cairo',
  createdAtRaw: '2026-10-19T10:20:30.123456+00:00',
  createdAt: DateTime.utc(2026, 10, 19, 10, 20, 30),
  statusChangedAt: DateTime.utc(2026, 10, 19, 10, 20, 30),
  isJobAvailable: true,
);
const _entitlements = ApplicationEntitlements(
  canApply: true,
  freeLimit: 3,
  freeWindowDays: 30,
  freeUsed: 1,
  freeRemaining: 2,
  subscriptionRemaining: 0,
  totalRemaining: 2,
);
