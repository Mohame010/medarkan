import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/applications/domain/usecases/applications_use_case.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';
import 'package:medarkan/features/jobs/domain/usecases/saved_jobs_use_case.dart';
import 'package:medarkan/features/jobs/presentation/cubit/saved_jobs_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../job_fixtures.dart';

class _MockSavedJobs extends Mock implements SavedJobsUseCase {}

class _MockApplications extends Mock implements ApplicationsUseCase {}

void main() {
  late _MockSavedJobs savedJobs;
  late _MockApplications applications;

  setUp(() {
    savedJobs = _MockSavedJobs();
    applications = _MockApplications();
    when(
      () => applications.mineForJobs(any()),
    ).thenAnswer((_) async => const ApiResult.success({}));
  });

  blocTest<SavedJobsCubit, SavedJobsState>(
    'loads saved jobs and their application states together',
    build: () {
      when(
        () => savedJobs.getAll(),
      ).thenAnswer((_) async => ApiResult.success([seekerJobFixture()]));
      return SavedJobsCubit(savedJobs: savedJobs, applications: applications);
    },
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      expect(cubit.state.status, SavedJobsStatus.loaded);
      expect(cubit.state.contains(seekerJobFixture().id), isTrue);
      verify(() => applications.mineForJobs([seekerJobFixture().id])).called(1);
    },
  );

  blocTest<SavedJobsCubit, SavedJobsState>(
    'saves and removes a job without changing other entries',
    build: () {
      when(
        () => savedJobs.save(seekerJobFixture()),
      ).thenAnswer((_) async => const ApiResult.success(null));
      when(
        () => savedJobs.remove(any()),
      ).thenAnswer((_) async => const ApiResult.success(null));
      return SavedJobsCubit(savedJobs: savedJobs, applications: applications);
    },
    act: (cubit) async {
      await cubit.toggle(seekerJobFixture());
      await cubit.toggle(seekerJobFixture());
    },
    verify: (cubit) {
      expect(cubit.state.jobs, isEmpty);
      expect(cubit.state.lastChangeSaved, isFalse);
      verify(() => savedJobs.save(seekerJobFixture())).called(1);
      verify(() => savedJobs.remove(seekerJobFixture().id)).called(1);
    },
  );

  blocTest<SavedJobsCubit, SavedJobsState>(
    'keeps current jobs when a local write fails',
    seed: () => SavedJobsState(
      status: SavedJobsStatus.loaded,
      jobs: <String, SeekerJob>{seekerJobFixture().id: seekerJobFixture()},
    ),
    build: () {
      when(() => savedJobs.remove(any())).thenAnswer(
        (_) async =>
            const ApiResult.failure(UnknownFailure(code: 'saved_jobs_error')),
      );
      return SavedJobsCubit(savedJobs: savedJobs, applications: applications);
    },
    act: (cubit) => cubit.toggle(seekerJobFixture()),
    verify: (cubit) {
      expect(cubit.state.contains(seekerJobFixture().id), isTrue);
      expect(cubit.state.errorCode, 'saved_jobs_error');
    },
  );
}
