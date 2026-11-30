import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:medarkan/core/images/jpeg_image_compressor.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_owner_cubits.dart';

class LegalAttachmentPickResult {
  const LegalAttachmentPickResult({
    required this.message,
    required this.isError,
  });

  final String message;
  final bool isError;
}

abstract final class LegalOwnerAttachmentPicker {
  static Future<LegalAttachmentPickResult?> pickImages(
    BuildContext context, {
    required ImageSource source,
    required VoidCallback onPreparingStart,
    required VoidCallback onPreparingEnd,
  }) async {
    final cubit = context.read<LegalRequestDraftCubit>();
    final remaining = 8 - cubit.stagedPages.length;
    if (remaining <= 0) return null;
    final picker = ImagePicker();
    final List<XFile> files;
    try {
      if (source == ImageSource.camera) {
        final file = await picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 95,
          maxWidth: 2400,
          maxHeight: 2400,
        );
        files = file == null ? const [] : [file];
      } else {
        files = await picker.pickMultiImage(
          imageQuality: 95,
          maxWidth: 2400,
          maxHeight: 2400,
        );
      }
    } catch (error, stackTrace) {
      AppLogger.error(
        'Opening attachment picker failed',
        tag: 'LegalAttachments',
        error: error,
        stackTrace: stackTrace,
      );
      if (context.mounted) {
        AppSnackBar.error(context, context.l10n.legalOwnerAttachmentPickError);
        return LegalAttachmentPickResult(
          message: context.l10n.legalOwnerAttachmentPickError,
          isError: true,
        );
      }
      return null;
    }
    if (!context.mounted) return null;
    if (files.isEmpty) {
      return LegalAttachmentPickResult(
        message: context.l10n.legalOwnerNoAttachmentsSelected,
        isError: false,
      );
    }

    onPreparingStart();
    var failed = false;
    var staged = 0;
    try {
      final availablePages = [
        for (var page = 1; page <= 8; page++)
          if (!cubit.stagedPages.contains(page)) page,
      ];
      for (var i = 0; i < files.length && i < availablePages.length; i++) {
        final original = await files[i].readAsBytes();
        final compressed = await compressToJpegUnder300Kb(original);
        if (!context.mounted) return null;
        if (compressed == null) {
          failed = true;
          continue;
        }
        cubit.stagePage(availablePages[i], compressed);
        staged++;
      }
    } catch (error, stackTrace) {
      failed = true;
      AppLogger.error(
        'Preparing attachments failed',
        tag: 'LegalAttachments',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      onPreparingEnd();
    }
    if (!context.mounted) return null;
    if (failed) {
      AppSnackBar.error(
        context,
        context.l10n.legalOwnerAttachmentCompressionError,
      );
      return LegalAttachmentPickResult(
        message: context.l10n.legalOwnerAttachmentCompressionError,
        isError: true,
      );
    }
    if (staged > 0) {
      final msg = context.l10n.legalOwnerAttachmentsReady(staged);
      AppSnackBar.success(context, msg);
      return LegalAttachmentPickResult(message: msg, isError: false);
    }
    return null;
  }
}
