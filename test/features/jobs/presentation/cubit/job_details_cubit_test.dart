import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/jobs/domain/entities/job.dart';
import 'package:medarkan/features/jobs/domain/repositories/job_repository.dart';
import 'package:medarkan/features/jobs/domain/usecases/owner_jobs_use_case.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_details_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_details_state.dart';
import 'package:mocktail/mocktail.dart';

import '../../job_fixtures.dart';

class _MockJobRepository extends Mock implements JobRepository {}

void main() {
  late _MockJobRepository repository;
  late OwnerJobsUseCase jobs;
  const id = '00000000-0000-4000-8000-000000000002';

  setUp(() {
    repository = _MockJobRepository();
    jobs = OwnerJobsUseCase(repository);
  });

  blocTest<JobDetailsCubit, JobDetailsState>(
    'reloads when screen showed open but server reports expired invalid_state',
    setUp: () {
      var reads = 0;
      when(() => repository.getById(id)).thenAnswer((_) async {
        reads++;
        return ApiResult.success(
          reads == 1
              ? jobFixture(expiresAt: DateTime.utc(2026, 11))
              : jobFixture(expiresAt: DateTime.utc(2026, 10, 18)),
        );
      });
      when(() => repository.close(id)).thenAnswer(
        (_) async => const ApiResult.failure(
          VerificationFailure(message: 'invalid_state', code: 'invalid_state'),
        ),
      );
    },
    build: () => JobDetailsCubit(jobId: id, jobs: jobs),
    act: (cubit) async {
      await cubit.load();
      await cubit.closeJob();
    },
    verify: (cubit) {
      expect(cubit.state.invalidStateReloaded, isTrue);
      expect(cubit.state.errorCode, 'invalid_state');
      expect(
        cubit.state.job!.displayStatus(DateTime.utc(2026, 10, 19)),
        JobDisplayStatus.expired,
      );
      verify(() => repository.getById(id)).called(2);
    },
  );

  blocTest<JobDetailsCubit, JobDetailsState>(
    'reopens a closed job with the selected duration and reloads it',
    setUp: () {
      when(() => repository.reopen(id, 30))
          .thenAnswer((_) async => const ApiResult.success(null));
      when(() => repository.getById(id))
          .thenAnswer((_) async => ApiResult.success(jobFixture()));
    },
    build: () => JobDetailsCubit(jobId: id, jobs: jobs),
    act: (cubit) => cubit.reopen(30),
    verify: (cubit) {
      verify(() => repository.reopen(id, 30)).called(1);
      expect(cubit.state.actionSucceeded, 'reopened');
    },
  );
}
