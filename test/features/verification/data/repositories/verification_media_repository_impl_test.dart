import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/features/verification/data/repositories/verification_media_repository_impl.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';

void main() {
  test('registers an in-app camera photo and cleans up both copies', () async {
    final repository = VerificationMediaRepositoryImpl();
    final directory = await Directory.systemTemp.createTemp(
      'verification_test_',
    );
    final photo = File('${directory.path}/capture.jpg');
    await photo.writeAsBytes([0xff, 0xd8, 0xff, 0xd9]);
    try {
      final captured = await repository.registerCapturedPhoto(
        VerificationSlot.cardFront,
        photo.path,
      );
      expect(captured.isSuccess, isTrue);
      expect(captured.dataOrNull?.originalPath, photo.path);

      final prepared = await repository.prepareForUpload(captured.dataOrNull!);
      expect(prepared.isSuccess, isTrue);
      final upload = File(prepared.dataOrNull!.uploadPath);
      expect(await upload.exists(), isTrue);

      await repository.cleanup();
      expect(await photo.exists(), isFalse);
      expect(await upload.exists(), isFalse);
    } finally {
      await repository.cleanup();
      await directory.delete(recursive: true);
    }
  });

  test('rejects a missing camera photo', () async {
    final repository = VerificationMediaRepositoryImpl();
    final result = await repository.registerCapturedPhoto(
      VerificationSlot.selfie,
      '${Directory.systemTemp.path}/nonexistent_verification_photo.jpg',
    );
    expect(result.isFailure, isTrue);
  });
}
