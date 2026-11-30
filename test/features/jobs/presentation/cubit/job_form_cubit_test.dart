import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/location/egypt_admin_location.dart';
import 'package:medarkan/core/location/egypt_location_repository.dart';
import 'package:medarkan/features/jobs/domain/entities/job_draft.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';
import 'package:medarkan/features/jobs/domain/repositories/job_repository.dart';
import 'package:medarkan/features/jobs/domain/usecases/owner_jobs_use_case.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_form_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_form_state.dart';
import 'package:medarkan/features/pharmacies/domain/repositories/pharmacy_repository.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/list_my_pharmacies_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../job_fixtures.dart';

class _MockJobRepository extends Mock implements JobRepository {}

class _MockPharmacyRepository extends Mock implements PharmacyRepository {}

class _FakeLocationRepository implements EgyptLocationRepository {
  @override
  Future<ApiResult<List<EgyptCenter>>> getCentersForGovernorates(
    Iterable<int> governorateIds,
  ) async => const ApiResult.success([]);
}

void main() {
  late _MockJobRepository jobRepository;
  late _MockPharmacyRepository pharmacyRepository;
  const jobId = '00000000-0000-4000-8000-000000000002';

  setUpAll(() {
    registerFallbackValue(
      const JobDraft(
        pharmacyId: '',
        title: '',
        description: '',
        targetRole: '',
        employmentType: '',
        area: null,
        salaryMinPiasters: null,
        salaryMaxPiasters: null,
        salaryPeriod: null,
        housingProvided: false,
        transportAllowance: false,
      ),
    );
  });

  setUp(() {
    jobRepository = _MockJobRepository();
    pharmacyRepository = _MockPharmacyRepository();
    when(
      () => pharmacyRepository.listMine(),
    ).thenAnswer((_) async => ApiResult.success([pharmacyFixture()]));
  });

  blocTest<JobFormCubit, JobFormState>(
    'creates a job with a single salary bound converted to piasters',
    setUp: () {
      when(
        () => jobRepository.create(any(), 14),
      ).thenAnswer((_) async => const ApiResult.success(jobId));
    },
    build: () => _build(null, jobRepository, pharmacyRepository),
    act: (cubit) async {
      await cubit.load();
      await _submit(cubit);
    },
    verify: (cubit) {
      final draft =
          verify(() => jobRepository.create(captureAny(), 14)).captured.single
              as JobDraft;
      expect(draft.salaryMinPiasters, 500000);
      expect(draft.salaryMaxPiasters, isNull);
      expect(cubit.state.createdJobId, jobId);
    },
  );

  blocTest<JobFormCubit, JobFormState>(
    'forwards structured location and optional questions',
    setUp: () {
      when(
        () => jobRepository.create(any(), 14),
      ).thenAnswer((_) async => const ApiResult.success(jobId));
    },
    build: () => _build(null, jobRepository, pharmacyRepository),
    act: (cubit) async {
      await cubit.load();
      await cubit.submit(
        pharmacyId: pharmacyFixture().id,
        title: 'Community pharmacist',
        description: '',
        targetRole: 'pharmacist',
        employmentType: 'full_time',
        area: 'Nasr City',
        centerCode: 'cairo',
        areaCode: 'nasr_city',
        streetOrNeighborhood: 'El Tayaran Street',
        questions: const [
          JobQuestion(
            id: 'work_under_pressure',
            text: 'Can you work under pressure?',
          ),
        ],
        salaryMinimumEgp: '',
        salaryMaximumEgp: '',
        salaryPeriod: null,
        housingProvided: false,
        transportAllowance: false,
        durationDays: 14,
      );
    },
    verify: (_) {
      final draft =
          verify(() => jobRepository.create(captureAny(), 14)).captured.single
              as JobDraft;
      expect(draft.centerCode, 'cairo');
      expect(draft.areaCode, 'nasr_city');
      expect(draft.streetOrNeighborhood, 'El Tayaran Street');
      expect(draft.questions.single.id, 'work_under_pressure');
    },
  );

  blocTest<JobFormCubit, JobFormState>(
    'rejects an incomplete structured location before the repository',
    build: () => _build(null, jobRepository, pharmacyRepository),
    act: (cubit) async {
      await cubit.load();
      await cubit.submit(
        pharmacyId: pharmacyFixture().id,
        title: 'Community pharmacist',
        description: '',
        targetRole: 'pharmacist',
        employmentType: 'full_time',
        area: '',
        centerCode: 'cairo',
        streetOrNeighborhood: 'El Tayaran Street',
        salaryMinimumEgp: '',
        salaryMaximumEgp: '',
        salaryPeriod: null,
        housingProvided: false,
        transportAllowance: false,
        durationDays: 14,
      );
    },
    verify: (cubit) {
      expect(cubit.state.errorCode, 'invalid_location_details');
      verifyNever(() => jobRepository.create(any(), any()));
    },
  );

  blocTest<JobFormCubit, JobFormState>(
    'reloads the job after update returns invalid_state',
    setUp: () {
      var reads = 0;
      when(() => jobRepository.getById(jobId)).thenAnswer((_) async {
        reads++;
        return ApiResult.success(
          jobFixture(status: reads == 1 ? 'open' : 'closed'),
        );
      });
      when(() => jobRepository.update(jobId, any())).thenAnswer(
        (_) async => const ApiResult.failure(
          VerificationFailure(message: 'invalid_state', code: 'invalid_state'),
        ),
      );
    },
    build: () => _build(jobId, jobRepository, pharmacyRepository),
    act: (cubit) async {
      await cubit.load();
      await _submit(cubit);
    },
    verify: (cubit) {
      expect(cubit.state.invalidStateReloaded, isTrue);
      expect(cubit.state.job!.status, 'closed');
      verify(() => jobRepository.getById(jobId)).called(2);
    },
  );

  const serverCodes = [
    'unauthorized',
    'profile_missing',
    'wrong_role',
    'pharmacy_not_found',
    'pharmacy_not_verified',
    'pharmacy_location_required',
    'invalid_title',
    'invalid_description',
    'invalid_area',
    'contact_info_not_allowed',
    'invalid_salary',
    'invalid_target_role',
    'invalid_employment_type',
    'invalid_duration',
    'unknown_reference',
    'too_many_open_jobs',
    'too_many_jobs_today',
    'job_not_found',
    'invalid_state',
    'invalid_filter',
  ];
  for (final code in serverCodes) {
    test(
      'preserves create server error code $code for localized mapping',
      () async {
        when(() => jobRepository.create(any(), 14)).thenAnswer(
          (_) async =>
              ApiResult.failure(VerificationFailure(message: code, code: code)),
        );
        final cubit = _build(null, jobRepository, pharmacyRepository);
        addTearDown(cubit.close);
        await cubit.load();
        await _submit(cubit);
        expect(cubit.state.errorCode, code);
      },
    );
  }
}

JobFormCubit _build(
  String? jobId,
  JobRepository jobs,
  PharmacyRepository pharmacies,
) => JobFormCubit(
  jobId: jobId,
  jobs: OwnerJobsUseCase(jobs),
  pharmacies: ListMyPharmaciesUseCase(pharmacies),
  locations: _FakeLocationRepository(),
);

Future<void> _submit(JobFormCubit cubit) => cubit.submit(
  pharmacyId: pharmacyFixture().id,
  title: 'Community pharmacist',
  description: 'A clear description with enough characters.',
  targetRole: 'pharmacist',
  employmentType: 'full_time',
  area: '',
  salaryMinimumEgp: '5000',
  salaryMaximumEgp: '',
  salaryPeriod: 'month',
  housingProvided: false,
  transportAllowance: true,
  durationDays: 14,
);
