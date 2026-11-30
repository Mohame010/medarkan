import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/jobs/domain/entities/job_page.dart';
import 'package:medarkan/features/jobs/domain/repositories/job_repository.dart';
import 'package:medarkan/features/jobs/domain/usecases/owner_jobs_use_case.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_list_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_list_state.dart';
import 'package:medarkan/features/pharmacies/domain/repositories/pharmacy_repository.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/list_my_pharmacies_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../job_fixtures.dart';

class _MockJobRepository extends Mock implements JobRepository {}
class _MockPharmacyRepository extends Mock implements PharmacyRepository {}

void main() {
  late _MockJobRepository jobRepository;
  late _MockPharmacyRepository pharmacyRepository;

  setUpAll(() {
    registerFallbackValue(JobListFilter.all);
    registerFallbackValue(DateTime.utc(2026));
  });

  setUp(() {
    jobRepository = _MockJobRepository();
    pharmacyRepository = _MockPharmacyRepository();
    when(() => pharmacyRepository.listMine())
        .thenAnswer((_) async => ApiResult.success([pharmacyFixture()]));
  });

  blocTest<JobListCubit, JobListState>(
    'applies status and pharmacy filters through the use case',
    setUp: () {
      when(
        () => jobRepository.listMine(
          filter: any(named: 'filter'),
          now: any(named: 'now'),
          pharmacyId: any(named: 'pharmacyId'),
          after: any(named: 'after'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => const ApiResult.success(JobPage(items: [], nextCursor: null)));
    },
    build: () => JobListCubit(
      jobs: OwnerJobsUseCase(jobRepository),
      pharmacies: ListMyPharmaciesUseCase(pharmacyRepository),
      now: () => DateTime.utc(2026, 10, 19),
    ),
    act: (cubit) async {
      await cubit.load();
      await cubit.setPharmacy(pharmacyFixture().id);
      await cubit.setFilter(JobListFilter.expired);
    },
    verify: (_) {
      verify(
        () => jobRepository.listMine(
          filter: JobListFilter.expired,
          now: DateTime.utc(2026, 10, 19),
          pharmacyId: pharmacyFixture().id,
          after: null,
          limit: 20,
        ),
      ).called(1);
    },
  );

  blocTest<JobListCubit, JobListState>(
    'passes the exact raw cursor to the next page and appends once',
    setUp: () {
      const cursor = JobCursor(
        createdAtRaw: '2026-10-19T10:20:30.123456+00:00',
        id: '00000000-0000-4000-8000-000000000002',
      );
      var calls = 0;
      when(
        () => jobRepository.listMine(
          filter: any(named: 'filter'),
          now: any(named: 'now'),
          pharmacyId: any(named: 'pharmacyId'),
          after: any(named: 'after'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async {
        calls++;
        return ApiResult.success(
          calls == 1
              ? JobPage(items: [jobFixture()], nextCursor: cursor)
              : JobPage(
                  items: [jobFixture(id: '00000000-0000-4000-8000-000000000001')],
                  nextCursor: null,
                ),
        );
      });
    },
    build: () => JobListCubit(
      jobs: OwnerJobsUseCase(jobRepository),
      pharmacies: ListMyPharmaciesUseCase(pharmacyRepository),
      now: () => DateTime.utc(2026, 10, 19),
    ),
    act: (cubit) async {
      await cubit.load();
      await cubit.loadMore();
    },
    verify: (cubit) {
      expect(cubit.state.items.map((item) => item.id).toSet().length, 2);
      final captured = verify(
        () => jobRepository.listMine(
          filter: JobListFilter.all,
          now: DateTime.utc(2026, 10, 19),
          pharmacyId: null,
          after: captureAny(named: 'after'),
          limit: 20,
        ),
      ).captured.whereType<JobCursor>().single;
      expect(captured.createdAtRaw, '2026-10-19T10:20:30.123456+00:00');
    },
  );
}
