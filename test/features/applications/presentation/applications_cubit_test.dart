import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/applications/domain/usecases/applications_use_case.dart';
import 'package:medarkan/features/applications/presentation/cubit/my_applications_cubit.dart';
import 'package:medarkan/features/applications/presentation/cubit/owner_applications_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockApplications extends Mock implements ApplicationsUseCase {}

void main() {
  late _MockApplications applications;

  setUp(() {
    applications = _MockApplications();
    when(
      () => applications.entitlements(),
    ).thenAnswer((_) async => const ApiResult.success(_entitlements));
  });

  test(
    'my applications loads quota and withdraws an active application',
    () async {
      when(() => applications.listMine(status: null)).thenAnswer(
        (_) async => ApiResult.success(MyApplicationPage(items: [_mine])),
      );
      when(
        () => applications.withdraw(_applicationId),
      ).thenAnswer((_) async => const ApiResult.success(null));
      final cubit = MyApplicationsCubit(applications: applications);

      await cubit.load();
      expect(cubit.state.entitlements, _entitlements);
      expect(cubit.state.items, [_mine]);

      await cubit.withdraw(_applicationId);
      expect(cubit.state.actionSucceeded, isTrue);
      verify(() => applications.withdraw(_applicationId)).called(1);
      await cubit.close();
    },
  );

  test(
    'owner loads applicants and changes only to an allowed target',
    () async {
      when(
        () => applications.listForJob(jobId: _jobId, status: null),
      ).thenAnswer(
        (_) async => ApiResult.success(OwnerApplicationPage(items: [_owner])),
      );
      when(
        () => applications.setOwnerStatus(
          applicationId: _applicationId,
          status: ApplicationStatuses.shortlisted,
        ),
      ).thenAnswer((_) async => const ApiResult.success(null));
      final cubit = OwnerApplicationsCubit(
        jobId: _jobId,
        applications: applications,
      );

      await cubit.load();
      expect(cubit.state.items, [_owner]);

      await cubit.setStatus(_applicationId, ApplicationStatuses.shortlisted);
      expect(cubit.state.actionSucceeded, isTrue);
      verify(
        () => applications.setOwnerStatus(
          applicationId: _applicationId,
          status: ApplicationStatuses.shortlisted,
        ),
      ).called(1);
      await cubit.close();
    },
  );

  test('owner refreshes stale applicants after invalid_state', () async {
    var listCalls = 0;
    when(() => applications.listForJob(jobId: _jobId, status: null)).thenAnswer(
      (_) async {
        listCalls += 1;
        return ApiResult.success(
          OwnerApplicationPage(items: listCalls == 1 ? [_owner] : const []),
        );
      },
    );
    when(
      () => applications.setOwnerStatus(
        applicationId: _applicationId,
        status: ApplicationStatuses.hired,
      ),
    ).thenAnswer(
      (_) async => const ApiResult.failure(
        VerificationFailure(message: 'invalid_state', code: 'invalid_state'),
      ),
    );
    final cubit = OwnerApplicationsCubit(
      jobId: _jobId,
      applications: applications,
    );

    await cubit.load();
    await cubit.setStatus(_applicationId, ApplicationStatuses.hired);

    expect(cubit.state.items, isEmpty);
    expect(cubit.state.actionErrorCode, 'invalid_state');
    expect(cubit.state.actionSucceeded, isFalse);
    verify(
      () => applications.listForJob(jobId: _jobId, status: null),
    ).called(2);
    await cubit.close();
  });
}

const _jobId = '00000000-0000-4000-8000-000000000002';
const _applicationId = '00000000-0000-4000-8000-000000000003';
const _entitlements = ApplicationEntitlements(
  canApply: true,
  freeLimit: 3,
  freeWindowDays: 30,
  freeUsed: 1,
  freeRemaining: 2,
  subscriptionRemaining: 0,
  totalRemaining: 2,
);
final _date = DateTime.utc(2026, 10, 19);
final _mine = MyApplication(
  id: _applicationId,
  jobId: _jobId,
  status: ApplicationStatuses.submitted,
  jobTitle: 'Pharmacist',
  pharmacyName: 'Test Pharmacy',
  governorateNameAr: 'القاهرة',
  governorateNameEn: 'Cairo',
  createdAtRaw: _date.toIso8601String(),
  createdAt: _date,
  statusChangedAt: _date,
  isJobAvailable: true,
);
final _owner = OwnerApplication(
  id: _applicationId,
  status: ApplicationStatuses.submitted,
  createdAtRaw: _date.toIso8601String(),
  createdAt: _date,
  statusChangedAt: _date,
  applicantFullName: 'Test Applicant',
  applicantKind: 'pharmacist',
  governorateNameAr: 'القاهرة',
  governorateNameEn: 'Cairo',
  contactPhone: '+201000000000',
);
