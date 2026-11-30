import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/domain/entities/verification_request.dart';
import 'package:medarkan/features/verification/domain/entities/verification_slot_file.dart';
import 'package:medarkan/features/verification/domain/usecases/capture_verification_photo_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/cleanup_verification_files_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/get_my_verification_request_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/prepare_verification_photo_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/start_verification_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/submit_verification_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/upload_verification_file_use_case.dart';

sealed class VerificationCaptureState {}

final class VerificationCaptureAwaitingSelfie
    extends VerificationCaptureState {}

final class VerificationCaptureReady extends VerificationCaptureState {
  VerificationCaptureReady({
    required this.request,
    this.files = const {},
    this.uploaded = const {},
    this.uploading = const {},
    this.failedUploads = const {},
    this.errorCode,
  });
  final VerificationRequest request;
  final Map<VerificationSlot, VerificationSlotFile> files;
  final Set<VerificationSlot> uploaded;
  final Set<VerificationSlot> uploading;
  final Set<VerificationSlot> failedUploads;
  final String? errorCode;

  VerificationCaptureReady copyWith({
    Map<VerificationSlot, VerificationSlotFile>? files,
    Set<VerificationSlot>? uploaded,
    Set<VerificationSlot>? uploading,
    Set<VerificationSlot>? failedUploads,
    String? Function()? errorCode,
  }) => VerificationCaptureReady(
    request: request,
    files: files ?? this.files,
    uploaded: uploaded ?? this.uploaded,
    uploading: uploading ?? this.uploading,
    failedUploads: failedUploads ?? this.failedUploads,
    errorCode: errorCode == null ? this.errorCode : errorCode(),
  );
}

final class VerificationCaptureSubmitted extends VerificationCaptureState {
  VerificationCaptureSubmitted(this.request);
  final VerificationRequest request;
}

class VerificationCaptureCubit extends Cubit<VerificationCaptureState> {
  VerificationCaptureCubit({
    required this.document,
    required GetMyVerificationRequestUseCase getRequest,
    required StartVerificationUseCase start,
    required CaptureVerificationPhotoUseCase capture,
    required PrepareVerificationPhotoUseCase prepare,
    required UploadVerificationFileUseCase upload,
    required SubmitVerificationUseCase submit,
    required CleanupVerificationFilesUseCase cleanup,
  }) : _getRequest = getRequest,
       _start = start,
       _capture = capture,
       _prepare = prepare,
       _upload = upload,
       _submit = submit,
       _cleanup = cleanup,
       super(VerificationCaptureAwaitingSelfie());
  final VerificationDocument document;
  final GetMyVerificationRequestUseCase _getRequest;
  final StartVerificationUseCase _start;
  final CaptureVerificationPhotoUseCase _capture;
  final PrepareVerificationPhotoUseCase _prepare;
  final UploadVerificationFileUseCase _upload;
  final SubmitVerificationUseCase _submit;
  final CleanupVerificationFilesUseCase _cleanup;
  VerificationKind get _kind => document.type == VerificationDocumentType.consultantBar
      ? VerificationKind.consultant
      : VerificationKind.practitioner;
  Future<String?> startChallenge() async {
    final sessionResult = await _start(
      document: document,
      consent: true,
      renew: _kind == VerificationKind.consultant ? document.renew : true,
      kind: _kind,
    );
    if (isClosed) return 'unknown';
    final session = sessionResult.dataOrNull;
    if (sessionResult.isFailure || session == null) {
      return sessionResult.failureOrNull?.code ?? 'unknown';
    }
    final requestResult = await _getRequest(kind: _kind);
    if (isClosed) return 'unknown';
    final request = requestResult.dataOrNull;
    if (requestResult.isFailure ||
        request == null ||
        request.id != session.requestId ||
        request.uploadBatchId != session.uploadBatchId) {
      return requestResult.failureOrNull?.code ?? 'request_not_found';
    }
    await _cleanup();
    if (isClosed) return 'unknown';
    emit(VerificationCaptureReady(request: request));
    return null;
  }

  Future<void> captureSlot(VerificationSlot slot, String path) async {
    final current = state;
    if (current is! VerificationCaptureReady) return;
    if (current.uploaded.contains(slot)) return;
    final result = await _capture(slot, path);
    if (isClosed) return;
    final file = result.dataOrNull;
    if (result.isFailure || file == null) {
      _emitError(current, result.failureOrNull?.code ?? 'unknown');
      return;
    }
    final prepared = await _prepare(file);
    if (isClosed) return;
    if (prepared.isFailure) {
      _emitError(current, prepared.failureOrNull?.code ?? 'unknown');
      return;
    }
    emit(current.copyWith(
      files: {...current.files, slot: prepared.dataOrNull!},
      failedUploads: {...current.failedUploads}..remove(slot),
      errorCode: () => null,
    ));
  }

  Future<void> uploadSlot(VerificationSlot slot) async {
    final current = state;
    if (current is! VerificationCaptureReady) return;
    if (current.uploading.contains(slot) || current.uploaded.contains(slot)) {
      return;
    }
    if (_isExpired(current.request)) {
      _emitError(current, 'challenge_expired');
      return;
    }
    final file = current.files[slot];
    if (file == null) return;
    emit(current.copyWith(
      uploading: {...current.uploading, slot},
      failedUploads: {...current.failedUploads}..remove(slot),
      errorCode: () => null,
    ));
    final result = await _upload(
      userId: current.request.userId,
      uploadBatchId: current.request.uploadBatchId,
      slot: slot,
      filePath: file.uploadPath,
    );
    if (isClosed) return;
    final latest = state;
    if (latest is! VerificationCaptureReady) return;
    if (result.isFailure && result.failureOrNull?.code != 'already_exists') {
      AppLogger.debug(
        'upload rejected: slot=${slot.name}, '
        'reason=${result.failureOrNull?.code ?? 'unknown'}, '
        'challengeExpired=${_isExpired(current.request)}',
        tag: 'VerificationCapture',
      );
      emit(latest.copyWith(
        uploading: {...latest.uploading}..remove(slot),
        failedUploads: {...latest.failedUploads, slot},
        errorCode: () => result.failureOrNull?.code ?? 'unknown',
      ));
      return;
    }
    emit(latest.copyWith(
      uploaded: {...latest.uploaded, slot},
      uploading: {...latest.uploading}..remove(slot),
      failedUploads: {...latest.failedUploads}..remove(slot),
      errorCode: () => null,
    ));
  }

  Future<void> submit() async {
    final current = state;
    if (current is! VerificationCaptureReady) return;
    if (_isExpired(current.request)) {
      _emitError(current, 'challenge_expired');
      return;
    }
    final result = await _submit(current.request.id, kind: _kind);
    if (isClosed) return;
    result.when(
      success: (_) => emit(VerificationCaptureSubmitted(current.request)),
      failure: (failure) => _emitError(current, failure.code ?? 'unknown'),
    );
  }

  bool _isExpired(VerificationRequest request) =>
      !DateTime.now().isBefore(request.challengeExpiresAt);

  void _emitError(VerificationCaptureReady current, String code) {
    emit(current.copyWith(errorCode: () => code));
  }

  @override
  Future<void> close() async {
    await _cleanup();
    return super.close();
  }
}
