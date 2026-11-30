import 'dart:io';

import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/core/verification/verification_evidence_slot.dart';
import 'package:medarkan/features/verification/domain/entities/verification_slot_file.dart';
import 'package:medarkan/features/verification/domain/repositories/verification_media_repository.dart';

class VerificationMediaRepositoryImpl implements VerificationMediaRepository {
  static const _temporaryPrefix = 'medarkan_verification_';
  final Set<String> _ownedPaths = <String>{};

  @override
  Future<ApiResult<VerificationSlotFile>> registerCapturedPhoto(
    VerificationEvidenceSlot slot,
    String path,
  ) async {
    try {
      if (!await File(path).exists()) {
        return const ApiResult.failure(
          ValidationFailure(message: 'Verification image is missing'),
        );
      }
      _ownedPaths.add(path);
      return ApiResult.success(
        VerificationSlotFile(slot: slot, originalPath: path, uploadPath: path),
      );
    } catch (_) {
      AppLogger.error('Verification photo registration failed');
      return const ApiResult.failure(UnknownFailure(message: 'camera_error'));
    }
  }

  @override
  Future<ApiResult<VerificationSlotFile>> prepareForUpload(
    VerificationSlotFile file,
  ) async {
    try {
      final source = File(file.originalPath);
      if (!await source.exists()) {
        return const ApiResult.failure(
          ValidationFailure(message: 'Verification image is missing'),
        );
      }

      final output = File(
        '${Directory.systemTemp.path}/$_temporaryPrefix${DateTime.now().microsecondsSinceEpoch}_${file.slot.key}.jpg',
      );
      await source.copy(output.path);
      _ownedPaths.add(output.path);

      final size = await output.length();
      if (size > 3 * 1024 * 1024) {
        await _deletePath(output.path);
        return const ApiResult.failure(
          ValidationFailure(
            message: 'Verification image is too large',
            code: 'image_too_large',
          ),
        );
      }

      return ApiResult.success(
        VerificationSlotFile(
          slot: file.slot,
          originalPath: file.originalPath,
          uploadPath: output.path,
        ),
      );
    } catch (_) {
      AppLogger.error('Verification image preparation failed');
      return const ApiResult.failure(
        UnknownFailure(message: 'image_prepare_error'),
      );
    }
  }

  @override
  Future<void> cleanup() async {
    final paths = List<String>.from(_ownedPaths);
    _ownedPaths.clear();
    for (final path in paths) {
      await _deletePath(path);
    }
  }

  @override
  Future<void> cleanupAtStartup() async {
    try {
      final directory = Directory.systemTemp;
      if (!await directory.exists()) return;
      await for (final entity in directory.list(followLinks: false)) {
        if (entity is File &&
            entity.uri.pathSegments.last.startsWith(_temporaryPrefix)) {
          await _deletePath(entity.path);
        }
      }
    } catch (e) {
      AppLogger.warning('Verification temp cleanup failed', error: e);
    }
  }

  Future<void> _deletePath(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (e) {
      AppLogger.warning('Verification temp file cleanup failed', error: e);
    }
  }
}
