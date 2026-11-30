import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/domain/entities/verification_request.dart';
import 'package:medarkan/features/verification/domain/entities/verification_session.dart';
import 'package:medarkan/features/verification/domain/entities/verification_slot_file.dart';
import 'package:medarkan/features/verification/domain/usecases/capture_verification_photo_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/cleanup_verification_files_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/get_my_verification_request_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/prepare_verification_photo_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/start_verification_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/submit_verification_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/upload_verification_file_use_case.dart';
import 'package:medarkan/features/verification/presentation/cubit/verification_capture_cubit.dart';
import 'package:mocktail/mocktail.dart';

class MockGetRequest extends Mock implements GetMyVerificationRequestUseCase {}

class MockStart extends Mock implements StartVerificationUseCase {}

class MockCapture extends Mock implements CaptureVerificationPhotoUseCase {}

class MockPrepare extends Mock implements PrepareVerificationPhotoUseCase {}

class MockUpload extends Mock implements UploadVerificationFileUseCase {}

class MockSubmit extends Mock implements SubmitVerificationUseCase {}

class MockCleanup extends Mock implements CleanupVerificationFilesUseCase {}

void main() {
  final document = VerificationDocument(
    type: VerificationDocumentType.syndicateCard,
    registrationNumber: '12345',
    branchId: 1,
    claimedExpiryDate: DateTime(2027),
    claimedExpiryYear: null,
  );

  test('creates the code only when selfie capture starts', () async {
    final start = MockStart();
    final getRequest = MockGetRequest();
    final cleanup = MockCleanup();
    final expiry = DateTime.now().add(const Duration(minutes: 30));
    final session = VerificationSession(
      requestId: 'request-id',
      document: document,
      challengeCode: 'ABC123',
      challengeExpiresAt: expiry,
      uploadBatchId: 'batch-id',
    );
    final request = VerificationRequest(
      id: session.requestId,
      userId: 'user-id',
      kind: 'pharmacist',
      documentType: document.type,
      status: 'draft',
      registrationNumber: document.registrationNumber,
      branchId: document.branchId,
      claimedExpiryDate: document.claimedExpiryDate,
      uploadBatchId: session.uploadBatchId,
      challengeCode: session.challengeCode,
      challengeExpiresAt: expiry,
      submittedAt: null,
    );
    when(
      () => start(document: document, consent: true, renew: true),
    ).thenAnswer((_) async => ApiResult.success(session));
    when(
      () => getRequest(),
    ).thenAnswer((_) async => ApiResult.success(request));
    when(() => cleanup()).thenAnswer((_) async {});

    final cubit = VerificationCaptureCubit(
      document: document,
      getRequest: getRequest,
      start: start,
      capture: MockCapture(),
      prepare: MockPrepare(),
      upload: MockUpload(),
      submit: MockSubmit(),
      cleanup: cleanup,
    );
    addTearDown(cubit.close);

    expect(cubit.state, isA<VerificationCaptureAwaitingSelfie>());
    verifyNever(() => start(document: document, consent: true, renew: true));

    expect(await cubit.startChallenge(), isNull);
    verify(
      () => start(document: document, consent: true, renew: true),
    ).called(1);
    expect(
      (cubit.state as VerificationCaptureReady).request.challengeCode,
      'ABC123',
    );
  });

  test('blocks upload locally when the challenge has expired', () async {
    final start = MockStart();
    final getRequest = MockGetRequest();
    final upload = MockUpload();
    final cleanup = MockCleanup();
    final expiry = DateTime.now().subtract(const Duration(minutes: 1));
    final session = VerificationSession(
      requestId: 'request-id',
      document: document,
      challengeCode: 'ABC123',
      challengeExpiresAt: expiry,
      uploadBatchId: 'batch-id',
    );
    final request = VerificationRequest(
      id: session.requestId,
      userId: 'user-id',
      kind: 'pharmacist',
      documentType: document.type,
      status: 'draft',
      registrationNumber: document.registrationNumber,
      branchId: document.branchId,
      claimedExpiryDate: document.claimedExpiryDate,
      uploadBatchId: session.uploadBatchId,
      challengeCode: session.challengeCode,
      challengeExpiresAt: expiry,
      submittedAt: null,
    );
    when(
      () => start(document: document, consent: true, renew: true),
    ).thenAnswer((_) async => ApiResult.success(session));
    when(
      () => getRequest(),
    ).thenAnswer((_) async => ApiResult.success(request));
    when(() => cleanup()).thenAnswer((_) async {});

    final cubit = VerificationCaptureCubit(
      document: document,
      getRequest: getRequest,
      start: start,
      capture: MockCapture(),
      prepare: MockPrepare(),
      upload: upload,
      submit: MockSubmit(),
      cleanup: cleanup,
    );
    addTearDown(cubit.close);
    expect(await cubit.startChallenge(), isNull);

    await cubit.uploadSlot(VerificationSlot.selfie);

    final state = cubit.state as VerificationCaptureReady;
    expect(state.errorCode, 'challenge_expired');
    verifyNever(
      () => upload(
        userId: 'user-id',
        uploadBatchId: 'batch-id',
        slot: VerificationSlot.selfie,
        filePath: any(named: 'filePath'),
      ),
    );
  });

  test('keeps capture page ready when Storage returns 403', () async {
    final start = MockStart();
    final getRequest = MockGetRequest();
    final capture = MockCapture();
    final prepare = MockPrepare();
    final upload = MockUpload();
    final cleanup = MockCleanup();
    final expiry = DateTime.now().add(const Duration(minutes: 30));
    final session = VerificationSession(
      requestId: 'request-id',
      document: document,
      challengeCode: 'ABC123',
      challengeExpiresAt: expiry,
      uploadBatchId: 'batch-id',
    );
    final request = VerificationRequest(
      id: session.requestId,
      userId: 'user-id',
      kind: 'pharmacist',
      documentType: document.type,
      status: 'draft',
      registrationNumber: document.registrationNumber,
      branchId: document.branchId,
      claimedExpiryDate: document.claimedExpiryDate,
      uploadBatchId: session.uploadBatchId,
      challengeCode: session.challengeCode,
      challengeExpiresAt: expiry,
      submittedAt: null,
    );
    const file = VerificationSlotFile(
      slot: VerificationSlot.selfie,
      originalPath: 'capture.jpg',
      uploadPath: 'upload.jpg',
    );
    when(
      () => start(document: document, consent: true, renew: true),
    ).thenAnswer((_) async => ApiResult.success(session));
    when(
      () => getRequest(),
    ).thenAnswer((_) async => ApiResult.success(request));
    when(() => cleanup()).thenAnswer((_) async {});
    when(
      () => capture(VerificationSlot.selfie, 'capture.jpg'),
    ).thenAnswer((_) async => const ApiResult.success(file));
    when(
      () => prepare(file),
    ).thenAnswer((_) async => const ApiResult.success(file));
    when(
      () => upload(
        userId: 'user-id',
        uploadBatchId: 'batch-id',
        slot: VerificationSlot.selfie,
        filePath: 'upload.jpg',
      ),
    ).thenAnswer(
      (_) async => const ApiResult.failure(
        StorageFailure(message: '403', code: 'storage_forbidden'),
      ),
    );

    final cubit = VerificationCaptureCubit(
      document: document,
      getRequest: getRequest,
      start: start,
      capture: capture,
      prepare: prepare,
      upload: upload,
      submit: MockSubmit(),
      cleanup: cleanup,
    );
    addTearDown(cubit.close);
    expect(await cubit.startChallenge(), isNull);
    await cubit.captureSlot(VerificationSlot.selfie, 'capture.jpg');
    await cubit.uploadSlot(VerificationSlot.selfie);

    final state = cubit.state as VerificationCaptureReady;
    expect(state.errorCode, 'storage_forbidden');
    expect(state.files[VerificationSlot.selfie], file);
  });

  test('exposes upload progress and allows retry after a failure', () async {
    final start = MockStart();
    final getRequest = MockGetRequest();
    final capture = MockCapture();
    final prepare = MockPrepare();
    final upload = MockUpload();
    final cleanup = MockCleanup();
    final firstUpload = Completer<ApiResult<void>>();
    final expiry = DateTime.now().add(const Duration(minutes: 30));
    final session = VerificationSession(
      requestId: 'request-id',
      document: document,
      challengeCode: 'ABC123',
      challengeExpiresAt: expiry,
      uploadBatchId: 'batch-id',
    );
    final request = VerificationRequest(
      id: session.requestId,
      userId: 'user-id',
      kind: 'pharmacist',
      documentType: document.type,
      status: 'draft',
      registrationNumber: document.registrationNumber,
      branchId: document.branchId,
      claimedExpiryDate: document.claimedExpiryDate,
      uploadBatchId: session.uploadBatchId,
      challengeCode: session.challengeCode,
      challengeExpiresAt: expiry,
      submittedAt: null,
    );
    const file = VerificationSlotFile(
      slot: VerificationSlot.selfie,
      originalPath: 'capture.jpg',
      uploadPath: 'upload.jpg',
    );
    when(
      () => start(document: document, consent: true, renew: true),
    ).thenAnswer((_) async => ApiResult.success(session));
    when(() => getRequest()).thenAnswer((_) async => ApiResult.success(request));
    when(() => cleanup()).thenAnswer((_) async {});
    when(
      () => capture(VerificationSlot.selfie, 'capture.jpg'),
    ).thenAnswer((_) async => const ApiResult.success(file));
    when(
      () => prepare(file),
    ).thenAnswer((_) async => const ApiResult.success(file));
    when(
      () => upload(
        userId: 'user-id',
        uploadBatchId: 'batch-id',
        slot: VerificationSlot.selfie,
        filePath: 'upload.jpg',
      ),
    ).thenAnswer((_) => firstUpload.future);

    final cubit = VerificationCaptureCubit(
      document: document,
      getRequest: getRequest,
      start: start,
      capture: capture,
      prepare: prepare,
      upload: upload,
      submit: MockSubmit(),
      cleanup: cleanup,
    );
    addTearDown(cubit.close);
    await cubit.startChallenge();
    await cubit.captureSlot(VerificationSlot.selfie, 'capture.jpg');

    final uploadFuture = cubit.uploadSlot(VerificationSlot.selfie);
    expect(
      (cubit.state as VerificationCaptureReady).uploading,
      contains(VerificationSlot.selfie),
    );

    firstUpload.complete(
      const ApiResult.failure(NetworkFailure()),
    );
    await uploadFuture;
    expect(
      (cubit.state as VerificationCaptureReady).failedUploads,
      contains(VerificationSlot.selfie),
    );

    when(
      () => upload(
        userId: 'user-id',
        uploadBatchId: 'batch-id',
        slot: VerificationSlot.selfie,
        filePath: 'upload.jpg',
      ),
    ).thenAnswer((_) async => const ApiResult.success(null));
    await cubit.uploadSlot(VerificationSlot.selfie);

    final retried = cubit.state as VerificationCaptureReady;
    expect(retried.uploaded, contains(VerificationSlot.selfie));
    expect(retried.uploading, isNot(contains(VerificationSlot.selfie)));
    expect(retried.failedUploads, isNot(contains(VerificationSlot.selfie)));
  });
}
