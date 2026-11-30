import 'dart:io';
import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/verification/verification_evidence_slot.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/domain/entities/verification_slot_file.dart';
import 'package:medarkan/features/verification/presentation/utils/verification_l10n_extensions.dart';

class VerificationSlotCard extends StatelessWidget {
  const VerificationSlotCard({
    required this.slot,
    required this.file,
    required this.isUploaded,
    required this.onCapture,
    required this.onUpload,
    this.title,
    this.description,
    this.icon,
    this.isUploading = false,
    this.hasUploadError = false,
    super.key,
  });

  final VerificationEvidenceSlot slot;
  final VerificationSlotFile? file;
  final bool isUploaded;
  final VoidCallback onCapture;
  final VoidCallback onUpload;
  final String? title;
  final String? description;
  final IconData? icon;
  final bool isUploading;
  final bool hasUploadError;

  IconData get _slotIcon =>
      icon ??
      switch (slot) {
        VerificationSlot.selfie => Icons.face_retouching_natural_outlined,
        VerificationSlot.cardFront => Icons.credit_card_outlined,
        VerificationSlot.cardBack => Icons.flip_to_back_outlined,
        VerificationSlot.certificate => Icons.school_outlined,
        _ => Icons.description_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;

    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: isUploaded
              ? AppColors.mintAccent
              : (isDark ? AppColors.outlineDark : AppColors.outlineLight),
          width: isUploaded ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SlotThumbnail(
                file: file,
                fallbackIcon: _slotIcon,
                isUploaded: isUploaded,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title ?? (slot as VerificationSlot).title(l10n),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      description ??
                          (slot as VerificationSlot).description(l10n),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textMutedLight,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _SlotActions(
            file: file,
            isUploaded: isUploaded,
            onCapture: onCapture,
            onUpload: onUpload,
            isUploading: isUploading,
            hasUploadError: hasUploadError,
          ),
        ],
      ),
    );
  }
}

class _SlotThumbnail extends StatelessWidget {
  const _SlotThumbnail({
    required this.file,
    required this.fallbackIcon,
    required this.isUploaded,
  });

  final VerificationSlotFile? file;
  final IconData fallbackIcon;
  final bool isUploaded;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Container(
            width: 60.0,
            height: 60.0,
            color: isDark
                ? AppColors.surfaceVariantDark
                : AppColors.inputBackground,
            child: file != null
                ? Image.file(
                    File(file!.originalPath),
                    fit: BoxFit.cover,
                    cacheWidth: 120,
                    cacheHeight: 120,
                  )
                : Icon(fallbackIcon, size: 28.0, color: AppColors.primaryTeal),
          ),
        ),
        if (isUploaded)
          PositionedDirectional(
            top: -4.0,
            end: -4.0,
            child: Container(
              padding: const EdgeInsetsDirectional.all(2.0),
              decoration: const BoxDecoration(
                color: AppColors.mintAccent,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, size: 14.0, color: Colors.white),
            ),
          ),
      ],
    );
  }
}

class _SlotActions extends StatelessWidget {
  const _SlotActions({
    required this.file,
    required this.isUploaded,
    required this.onCapture,
    required this.onUpload,
    required this.isUploading,
    required this.hasUploadError,
  });

  final VerificationSlotFile? file;
  final bool isUploaded;
  final VoidCallback onCapture;
  final VoidCallback onUpload;
  final bool isUploading;
  final bool hasUploadError;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (isUploaded) {
      return Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.softTealContainer,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle_outline,
              size: 16.0,
              color: AppColors.primaryTeal,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              l10n.verificationSlotUploaded,
              style: const TextStyle(
                fontSize: 12.0,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryTeal,
              ),
            ),
          ],
        ),
      );
    }

    if (isUploading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.verificationSlotUploading,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          const LinearProgressIndicator(),
        ],
      );
    }

    if (file != null) {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: onUpload,
              icon: Icon(
                hasUploadError
                    ? Icons.refresh_rounded
                    : Icons.cloud_upload_outlined,
                size: 18.0,
              ),
              label: Text(
                hasUploadError
                    ? l10n.verificationUploadTryAgain
                    : l10n.verificationActionUpload,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          IconButton.outlined(
            onPressed: onCapture,
            icon: const Icon(Icons.refresh, size: 20.0),
            tooltip: l10n.verificationActionRetake,
          ),
        ],
      );
    }

    return OutlinedButton.icon(
      onPressed: onCapture,
      icon: const Icon(Icons.camera_alt_outlined, size: 18.0),
      label: Text(l10n.verificationActionCapture),
    );
  }
}
