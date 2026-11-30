import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/location/egypt_location_repository.dart';
import 'package:medarkan/features/jobs/domain/entities/job_draft.dart';
import 'package:medarkan/features/jobs/domain/entities/job_validation.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';
import 'package:medarkan/features/jobs/domain/usecases/owner_jobs_use_case.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_form_state.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/list_my_pharmacies_use_case.dart';

class JobFormCubit extends Cubit<JobFormState> {
  JobFormCubit({
    required this.jobId,
    required OwnerJobsUseCase jobs,
    required ListMyPharmaciesUseCase pharmacies,
    required EgyptLocationRepository locations,
  }) : _jobs = jobs,
       _pharmacies = pharmacies,
       _locations = locations,
       super(const JobFormState());

  final String? jobId;
  final OwnerJobsUseCase _jobs;
  final ListMyPharmaciesUseCase _pharmacies;
  final EgyptLocationRepository _locations;

  Future<void> load() async {
    emit(state.copyWith(status: JobFormStatus.loading));
    final pharmaciesResult = await _pharmacies();
    if (isClosed) return;
    if (pharmaciesResult.isFailure) {
      _failure(pharmaciesResult.failureOrNull?.code);
      return;
    }
    final pharmacies = pharmaciesResult.dataOrNull ?? const [];
    final locationsResult = await _locations.getCentersForGovernorates(
      pharmacies.map((item) => item.governorateId),
    );
    if (isClosed) return;
    if (locationsResult.isFailure) {
      _failure(locationsResult.failureOrNull?.code);
      return;
    }
    final centers = locationsResult.dataOrNull ?? const [];
    if (jobId == null) {
      emit(
        state.copyWith(
          status: JobFormStatus.ready,
          pharmacies: pharmacies,
          centers: centers,
        ),
      );
      return;
    }
    final jobResult = await _jobs.get(jobId!);
    if (isClosed) return;
    if (jobResult.isFailure || jobResult.dataOrNull == null) {
      _failure(jobResult.failureOrNull?.code ?? 'job_not_found');
      return;
    }
    emit(
      state.copyWith(
        status: JobFormStatus.ready,
        job: () => jobResult.dataOrNull,
        pharmacies: pharmacies,
        centers: centers,
      ),
    );
  }

  Future<void> submit({
    required String pharmacyId,
    required String title,
    required String description,
    required String targetRole,
    required String employmentType,
    required String area,
    String centerCode = '',
    String areaCode = '',
    String streetOrNeighborhood = '',
    List<JobQuestion> questions = const [],
    required String salaryMinimumEgp,
    required String salaryMaximumEgp,
    required String? salaryPeriod,
    required bool housingProvided,
    required bool transportAllowance,
    required int durationDays,
  }) async {
    final code = _validationCode(
      title: title,
      description: description,
      area: area,
      minimum: salaryMinimumEgp,
      maximum: salaryMaximumEgp,
      period: salaryPeriod,
    );
    if (code != null) {
      _failure(code);
      return;
    }
    final hasLocationDetails =
        centerCode.isNotEmpty ||
        areaCode.isNotEmpty ||
        streetOrNeighborhood.trim().isNotEmpty;
    if (hasLocationDetails &&
        (centerCode.isEmpty ||
            areaCode.isEmpty ||
            streetOrNeighborhood.trim().length < 2 ||
            streetOrNeighborhood.trim().length > 120)) {
      _failure('invalid_location_details');
      return;
    }
    final normalizedQuestions = questions
        .map((item) => JobQuestion(id: item.id, text: item.text.trim()))
        .where((item) => item.text.isNotEmpty)
        .toList(growable: false);
    if (normalizedQuestions.length > 5 ||
        normalizedQuestions.any((item) => item.text.length > 200)) {
      _failure('invalid_questions');
      return;
    }
    final draft = JobDraft(
      pharmacyId: pharmacyId,
      title: title.trim(),
      description: description.trim(),
      targetRole: targetRole,
      employmentType: employmentType,
      area: area.trim().isEmpty ? null : area.trim(),
      centerCode: centerCode,
      areaCode: areaCode,
      streetOrNeighborhood: streetOrNeighborhood.trim(),
      questions: normalizedQuestions,
      salaryMinPiasters: JobValidation.egpToPiasters(salaryMinimumEgp),
      salaryMaxPiasters: JobValidation.egpToPiasters(salaryMaximumEgp),
      salaryPeriod:
          salaryMinimumEgp.trim().isEmpty && salaryMaximumEgp.trim().isEmpty
          ? null
          : salaryPeriod,
      housingProvided: housingProvided,
      transportAllowance: transportAllowance,
    );
    emit(
      state.copyWith(status: JobFormStatus.submitting, errorCode: () => null),
    );
    String? createdId;
    String? failureCode;
    if (jobId == null) {
      final result = await _jobs.create(draft, durationDays);
      if (result.isSuccess) {
        createdId = result.dataOrNull;
      } else {
        failureCode = result.failureOrNull?.code ?? 'unknown';
      }
    } else {
      final result = await _jobs.update(jobId!, draft);
      if (result.isFailure) {
        failureCode = result.failureOrNull?.code ?? 'unknown';
      }
    }
    if (isClosed) return;
    if (failureCode == null) {
      emit(
        state.copyWith(
          status: JobFormStatus.success,
          createdJobId: () => createdId ?? jobId,
        ),
      );
      return;
    }
    if (failureCode == 'invalid_state' && jobId != null) {
      final refreshed = await _jobs.get(jobId!);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: JobFormStatus.failure,
          job: () => refreshed.dataOrNull ?? state.job,
          errorCode: () => 'invalid_state',
          invalidStateReloaded: true,
        ),
      );
      return;
    }
    _failure(failureCode);
  }

  String? _validationCode({
    required String title,
    required String description,
    required String area,
    required String minimum,
    required String maximum,
    required String? period,
  }) {
    final titleError = JobValidation.validateTitle(title);
    if (titleError != null) return _code(titleError, 'invalid_title');
    final descriptionError = JobValidation.validateDescription(description);
    if (descriptionError != null) {
      return _code(descriptionError, 'invalid_description');
    }
    final areaError = JobValidation.validateArea(area);
    if (areaError != null) return _code(areaError, 'invalid_area');
    final min = JobValidation.egpToPiasters(minimum);
    final max = JobValidation.egpToPiasters(maximum);
    if ((minimum.trim().isNotEmpty && min == null) ||
        (maximum.trim().isNotEmpty && max == null)) {
      return 'invalid_salary';
    }
    final salaryError = JobValidation.validateSalary(
      minimumPiasters: min,
      maximumPiasters: max,
      period: period,
    );
    return salaryError == null ? null : 'invalid_salary';
  }

  String _code(JobFieldError error, String fallback) =>
      error == JobFieldError.contactInfo
      ? 'contact_info_not_allowed'
      : fallback;

  void _failure(String? code) => emit(
    state.copyWith(
      status: code == 'offline' ? JobFormStatus.offline : JobFormStatus.failure,
      errorCode: () => code ?? 'unknown',
    ),
  );
}
