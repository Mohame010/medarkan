import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/auth/domain/usecases/get_my_roles_use_case.dart';
import 'package:medarkan/features/applications/domain/usecases/applications_use_case.dart';
import 'package:medarkan/features/jobs/domain/entities/job_search_filters.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job_page.dart';
import 'package:medarkan/features/jobs/domain/usecases/search_jobs_use_case.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_state.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_governorates_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../job_fixtures.dart';

class _MockJobs extends Mock implements SearchJobsUseCase {}

class _MockRoles extends Mock implements GetMyRolesUseCase {}

class _MockGovernorates extends Mock implements GetGovernoratesUseCase {}

class _MockApplications extends Mock implements ApplicationsUseCase {}

class _FakeFilters extends Fake implements JobSearchFilters {}

class _FakeCursor extends Fake implements SeekerJobCursor {}

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeFilters());
    registerFallbackValue(_FakeCursor());
  });

  late _MockJobs jobs;
  late _MockRoles roles;
  late _MockGovernorates governorates;

  setUp(() {
    jobs = _MockJobs();
    roles = _MockRoles();
    governorates = _MockGovernorates();
    when(() => jobs.hasSessionLocation).thenReturn(false);
    when(() => jobs.dispose()).thenAnswer((_) async {});
    when(() => jobs.clearLocation()).thenAnswer((_) async {});
    when(
      () => roles(),
    ).thenAnswer((_) async => const ApiResult.success(<String>['pharmacist']));
    when(
      () => governorates(),
    ).thenAnswer((_) async => const ApiResult.success(<Governorate>[_cairo]));
  });

  blocTest<SeekerJobSearchCubit, SeekerJobSearchState>(
    'initial load defaults a single practitioner role and loads jobs',
    build: () {
      when(
        () => jobs.search(
          filters: any(named: 'filters'),
          after: any(named: 'after'),
        ),
      ).thenAnswer((_) async => ApiResult.success(_page([seekerJobFixture()])));
      return _build(jobs, roles, governorates);
    },
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      expect(cubit.state.status, SeekerJobSearchStatus.loaded);
      expect(cubit.state.filters.targetRole, 'pharmacist');
      expect(cubit.state.items, hasLength(1));
    },
  );

  blocTest<SeekerJobSearchCubit, SeekerJobSearchState>(
    'an owner with one practitioner role keeps the practitioner filter',
    build: () {
      when(() => roles()).thenAnswer(
        (_) async =>
            const ApiResult.success(<String>['pharmacist', 'pharmacy_owner']),
      );
      when(
        () => jobs.search(
          filters: any(named: 'filters'),
          after: any(named: 'after'),
        ),
      ).thenAnswer((_) async => const ApiResult.success(_emptyPage));
      return _build(jobs, roles, governorates);
    },
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      expect(cubit.state.filters.targetRole, 'pharmacist');
      expect(cubit.state.status, SeekerJobSearchStatus.empty);
    },
  );

  test('rapid filter changes debounce to the latest request', () async {
    when(
      () => jobs.search(
        filters: any(named: 'filters'),
        after: any(named: 'after'),
      ),
    ).thenAnswer((_) async => ApiResult.success(_page([seekerJobFixture()])));
    final cubit = _build(
      jobs,
      roles,
      governorates,
      debounce: const Duration(milliseconds: 20),
    );
    cubit.applyFilters(const JobSearchFilters(targetRole: 'intern'));
    cubit.applyFilters(const JobSearchFilters(employmentType: 'shift'));
    await Future<void>.delayed(const Duration(milliseconds: 50));

    verify(
      () => jobs.search(
        filters: const JobSearchFilters(employmentType: 'shift'),
        after: null,
      ),
    ).called(1);
    verifyNever(
      () => jobs.search(
        filters: const JobSearchFilters(targetRole: 'intern'),
        after: null,
      ),
    );
    await cubit.close();
  });

  test('late result from a superseded filter request is ignored', () async {
    final first = Completer<ApiResult<SeekerJobPage>>();
    final second = Completer<ApiResult<SeekerJobPage>>();
    when(
      () => jobs.search(
        filters: const JobSearchFilters(targetRole: 'intern'),
        after: null,
      ),
    ).thenAnswer((_) => first.future);
    when(
      () => jobs.search(
        filters: const JobSearchFilters(employmentType: 'shift'),
        after: null,
      ),
    ).thenAnswer((_) => second.future);
    final cubit = _build(jobs, roles, governorates, debounce: Duration.zero);
    cubit.applyFilters(const JobSearchFilters(targetRole: 'intern'));
    await Future<void>.delayed(Duration.zero);
    cubit.applyFilters(const JobSearchFilters(employmentType: 'shift'));
    await Future<void>.delayed(Duration.zero);
    second.complete(
      ApiResult.success(_page([seekerJobFixture(id: _secondId)])),
    );
    await Future<void>.delayed(Duration.zero);
    first.complete(ApiResult.success(_page([seekerJobFixture()])));
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.filters.employmentType, 'shift');
    expect(cubit.state.items.single.id, _secondId);
    await cubit.close();
  });

  test('load more is guarded and de-duplicates ids', () async {
    final nextPage = Completer<ApiResult<SeekerJobPage>>();
    when(
      () => jobs.search(
        filters: const JobSearchFilters(),
        after: const SeekerJobCursor(createdAtRaw: _raw, id: _secondId),
      ),
    ).thenAnswer((_) => nextPage.future);
    final cubit = _build(jobs, roles, governorates);
    cubit.emit(
      SeekerJobSearchState(
        status: SeekerJobSearchStatus.loaded,
        items: [seekerJobFixture()],
        nextCursor: const SeekerJobCursor(createdAtRaw: _raw, id: _secondId),
      ),
    );
    final firstCall = cubit.loadMore();
    final secondCall = cubit.loadMore();
    nextPage.complete(
      ApiResult.success(
        _page([seekerJobFixture(), seekerJobFixture(id: _secondId)]),
      ),
    );
    await Future.wait([firstCall, secondCall]);

    expect(cubit.state.items.map((item) => item.id), [
      seekerJobFixture().id,
      _secondId,
    ]);
    verify(
      () => jobs.search(
        filters: const JobSearchFilters(),
        after: const SeekerJobCursor(createdAtRaw: _raw, id: _secondId),
      ),
    ).called(1);
    await cubit.close();
  });

  test('offline load can retry successfully', () async {
    var attempts = 0;
    when(
      () => jobs.search(
        filters: any(named: 'filters'),
        after: any(named: 'after'),
      ),
    ).thenAnswer((_) async {
      attempts++;
      return attempts == 1
          ? const ApiResult.failure(NetworkFailure(code: 'offline'))
          : ApiResult.success(_page([seekerJobFixture()]));
    });
    final cubit = _build(jobs, roles, governorates);
    await cubit.load();
    expect(cubit.state.status, SeekerJobSearchStatus.offline);
    await cubit.retry();
    expect(cubit.state.status, SeekerJobSearchStatus.loaded);
    await cubit.close();
  });

  test(
    'state and close expose no coordinates and dispose the session',
    () async {
      final cubit = _build(jobs, roles, governorates);
      expect(cubit.state.props.whereType<double>(), isEmpty);
      expect(cubit.state.toString(), isNot(contains('30.044')));
      await cubit.close();
      verify(() => jobs.dispose()).called(1);
    },
  );
}

SeekerJobSearchCubit _build(
  SearchJobsUseCase jobs,
  GetMyRolesUseCase roles,
  GetGovernoratesUseCase governorates, {
  Duration debounce = const Duration(milliseconds: 350),
}) => SeekerJobSearchCubit(
  jobs: jobs,
  getRoles: roles,
  getGovernorates: governorates,
  applications: _applicationsWithoutMatches(),
  debounceDuration: debounce,
);

ApplicationsUseCase _applicationsWithoutMatches() {
  final applications = _MockApplications();
  when(
    () => applications.mineForJobs(any()),
  ).thenAnswer((_) async => const ApiResult.success({}));
  return applications;
}

SeekerJobPage _page(List<SeekerJob> items) =>
    SeekerJobPage(items: items, nextCursor: null);

const _emptyPage = SeekerJobPage(items: <SeekerJob>[], nextCursor: null);
const _cairo = Governorate(id: 1, nameAr: 'القاهرة', nameEn: 'Cairo');
const _raw = '2026-10-19T10:20:30.123456+00:00';
const _secondId = '00000000-0000-4000-8000-000000000003';
