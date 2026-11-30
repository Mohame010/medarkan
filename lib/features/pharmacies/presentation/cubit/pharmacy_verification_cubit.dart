import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/home/domain/usecases/get_my_profile_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy_validation.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy_verification.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/get_pharmacy_request_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/get_pharmacy_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/start_pharmacy_verification_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/submit_pharmacy_verification_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/upload_pharmacy_evidence_use_case.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_verification_state.dart';
import 'package:medarkan/features/verification/domain/usecases/capture_verification_photo_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/cleanup_verification_files_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/prepare_verification_photo_use_case.dart';

class PharmacyVerificationCubit extends Cubit<PharmacyVerificationState> {
  PharmacyVerificationCubit({
    required this.pharmacyId,
    required GetPharmacyUseCase getPharmacy,
    required GetPharmacyRequestUseCase getRequest,
    required GetMyProfileUseCase getProfile,
    required StartPharmacyVerificationUseCase start,
    required CaptureVerificationPhotoUseCase capture,
    required PrepareVerificationPhotoUseCase prepare,
    required UploadPharmacyEvidenceUseCase upload,
    required SubmitPharmacyVerificationUseCase submit,
    required CleanupVerificationFilesUseCase cleanup,
  }) : _getPharmacy = getPharmacy,
       _getRequest = getRequest,
       _getProfile = getProfile,
       _start = start,
       _capture = capture,
       _prepare = prepare,
       _upload = upload,
       _submit = submit,
       _cleanup = cleanup,
       super(const PharmacyVerificationState());

  final String pharmacyId;
  final GetPharmacyUseCase _getPharmacy;
  final GetPharmacyRequestUseCase _getRequest;
  final GetMyProfileUseCase _getProfile;
  final StartPharmacyVerificationUseCase _start;
  final CaptureVerificationPhotoUseCase _capture;
  final PrepareVerificationPhotoUseCase _prepare;
  final UploadPharmacyEvidenceUseCase _upload;
  final SubmitPharmacyVerificationUseCase _submit;
  final CleanupVerificationFilesUseCase _cleanup;
  final Map<PharmacyEvidenceSlot, String> _lastAttemptPath = {};

  Future<void> load() async {
    emit(state.copyWith(status: PharmacyVerificationStatus.loading));
    final pharmacyResult = await _getPharmacy(pharmacyId);
    final requestResult = await _getRequest(pharmacyId);
    final profileResult = await _getProfile();
    if (isClosed) return;
    if (pharmacyResult.isFailure ||
        requestResult.isFailure ||
        profileResult.isFailure) {
      return _emitFailure(
        pharmacyResult.failureOrNull?.code ??
            requestResult.failureOrNull?.code ??
            profileResult.failureOrNull?.code,
      );
    }
    final pharmacy = pharmacyResult.dataOrNull;
    final request = requestResult.dataOrNull;
    final profile = profileResult.dataOrNull;
    if (pharmacy == null) return _emitFailure('pharmacy_not_found');
    final relation = request?.isOpen == true
        ? request!.relation
        : PharmacyApplicantRelation.licenseHolder;
    final suggestedName = request?.isOpen == true
        ? request!.applicantFullName
        : _suggestName(relation, pharmacy, profile?.fullName ?? '');
    emit(
      state.copyWith(
        status: PharmacyVerificationStatus.ready,
        pharmacy: () => pharmacy,
        request: () => request,
        profileName: profile?.fullName ?? '',
        relation: relation,
        idType: request?.isOpen == true
            ? request!.idType
            : PharmacyApplicantIdType.syndicateCard,
        applicantName: suggestedName,
        session: () => request?.status == 'draft'
            ? PharmacyVerificationSession(
                requestId: request!.id,
                challengeCode: request.challengeCode,
                challengeExpiresAt: request.challengeExpiresAt,
                uploadBatchId: request.uploadBatchId,
              )
            : null,
      ),
    );
  }

  void setConsent(bool value) => emit(state.copyWith(consent: value));

  void setRelation(PharmacyApplicantRelation relation) {
    final pharmacy = state.pharmacy;
    if (pharmacy == null) return;
    emit(
      state.copyWith(
        relation: relation,
        applicantName: _suggestName(relation, pharmacy, state.profileName),
        nameError: () => null,
        files: const {},
        uploads: const {},
      ),
    );
  }

  void setIdType(PharmacyApplicantIdType value) =>
      emit(state.copyWith(idType: value));

  void setApplicantName(String value) =>
      emit(state.copyWith(applicantName: value, nameError: () => null));

  void validateApplicantName() => emit(
    state.copyWith(
      nameError: () => PharmacyValidation.personalName(state.applicantName),
    ),
  );

  Future<bool> startOrResume() => _startSession(renew: false);

  Future<bool> renew() async {
    await _cleanup();
    if (isClosed) return false;
    _lastAttemptPath.clear();
    emit(state.copyWith(files: const {}, uploads: const {}));
    return _startSession(renew: true);
  }

  Future<bool> _startSession({required bool renew}) async {
    final nameError = PharmacyValidation.personalName(state.applicantName);
    if (nameError != null) {
      emit(state.copyWith(nameError: () => nameError));
      return false;
    }
    if (!state.consent) {
      emit(state.copyWith(errorCode: () => 'consent_required'));
      return false;
    }
    emit(
      state.copyWith(
        status: renew
            ? PharmacyVerificationStatus.renewing
            : PharmacyVerificationStatus.starting,
        errorCode: () => null,
      ),
    );
    final result = await _start(
      pharmacyId: pharmacyId,
      relation: state.relation,
      idType: state.idType,
      applicantFullName: state.applicantName.trim(),
      consent: true,
      renew: renew,
    );
    if (isClosed) return false;
    if (result.isFailure) {
      _emitFailure(result.failureOrNull?.code);
      return false;
    }
    emit(
      state.copyWith(
        status: PharmacyVerificationStatus.codeReady,
        session: () => result.dataOrNull,
        files: renew ? const {} : state.files,
        uploads: renew ? const {} : state.uploads,
        renewRequired: false,
      ),
    );
    return true;
  }

  Future<void> capture(PharmacyEvidenceSlot slot, String path) async {
    if (state.uploads[slot] == EvidenceUploadStatus.uploaded) {
      emit(state.copyWith(renewRequired: true));
      return;
    }
    final registered = await _capture(slot, path);
    if (isClosed) return;
    if (registered.isFailure || registered.dataOrNull == null) {
      return _emitFailure(registered.failureOrNull?.code);
    }
    final prepared = await _prepare(registered.dataOrNull!);
    if (isClosed) return;
    if (prepared.isFailure || prepared.dataOrNull == null) {
      return _emitFailure(prepared.failureOrNull?.code);
    }
    emit(
      state.copyWith(
        files: {...state.files, slot: prepared.dataOrNull!},
        uploads: {...state.uploads, slot: EvidenceUploadStatus.captured},
        errorCode: () => null,
      ),
    );
  }

  Future<void> upload(PharmacyEvidenceSlot slot) async {
    final session = state.session;
    final file = state.files[slot];
    if (session == null || file == null) return;
    final previousAttempt = _lastAttemptPath[slot];
    _lastAttemptPath[slot] = file.uploadPath;
    emit(
      state.copyWith(
        uploads: {...state.uploads, slot: EvidenceUploadStatus.uploading},
        errorCode: () => null,
      ),
    );
    final result = await _upload(
      uploadBatchId: session.uploadBatchId,
      slot: slot,
      filePath: file.uploadPath,
    );
    if (isClosed) return;
    final code = result.failureOrNull?.code;
    final duplicateSameFile =
        code == 'already_exists' && previousAttempt == file.uploadPath;
    if (result.isSuccess || duplicateSameFile) {
      emit(
        state.copyWith(
          uploads: {...state.uploads, slot: EvidenceUploadStatus.uploaded},
        ),
      );
      return;
    }
    if (code == 'already_exists') {
      emit(
        state.copyWith(
          uploads: {...state.uploads, slot: EvidenceUploadStatus.failed},
          renewRequired: true,
          errorCode: () => code,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        uploads: {...state.uploads, slot: EvidenceUploadStatus.failed},
        errorCode: () => code ?? 'unknown',
        status: code == 'offline'
            ? PharmacyVerificationStatus.offline
            : state.status,
      ),
    );
  }

  Future<void> submit() async {
    final session = state.session;
    if (session == null || !state.allUploaded) return;
    emit(
      state.copyWith(
        status: PharmacyVerificationStatus.submitting,
        errorCode: () => null,
      ),
    );
    final result = await _submit(session.requestId);


    if (isClosed) return;
    if (result.isSuccess) {
      await _cleanup();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PharmacyVerificationStatus.submitted,
          files: const {},
          uploads: const {},
        ),
      );
      return;
    }
    final code = result.failureOrNull?.code ?? 'unknown';
    if (code == 'missing_files' && state.allUploaded) {
      emit(
        state.copyWith(
          status: PharmacyVerificationStatus.codeReady,
          errorCode: () => code,
          renewRequired: true,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: code == 'offline'
            ? PharmacyVerificationStatus.offline
            : PharmacyVerificationStatus.codeReady,
        errorCode: () => code,
      ),
    );
  }

  void clearTransientError() => emit(
    state.copyWith(
      errorCode: () => null,
      status: state.session == null
          ? PharmacyVerificationStatus.ready
          : PharmacyVerificationStatus.codeReady,
    ),
  );

  void dismissRenewRequired() => emit(state.copyWith(renewRequired: false));

  void _emitFailure(String? code) => emit(
    state.copyWith(
      status: code == 'offline'
          ? PharmacyVerificationStatus.offline
          : PharmacyVerificationStatus.failure,
      errorCode: () => code ?? 'unknown',
    ),
  );

  static String _suggestName(
    PharmacyApplicantRelation relation,
    dynamic pharmacy,
    String profileName,
  ) => switch (relation) {
    PharmacyApplicantRelation.licenseHolder =>
      pharmacy.licenseHolderName as String,
    PharmacyApplicantRelation.manager => pharmacy.managerName as String,
    PharmacyApplicantRelation.lesseePartner => profileName,
  };

  @override
  Future<void> close() async {
    await _cleanup();
    return super.close();
  }
}
