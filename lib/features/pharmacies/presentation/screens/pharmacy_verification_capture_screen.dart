import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy_verification.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_verification_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_verification_state.dart';
import 'package:medarkan/features/pharmacies/presentation/utils/pharmacy_l10n.dart';
import 'package:medarkan/features/verification/presentation/screens/verification_camera_screen.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_challenge_card.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_slot_card.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_step_header.dart';

class PharmacyVerificationCaptureScreen extends StatelessWidget {
  const PharmacyVerificationCaptureScreen({
    required this.onSubmitted,
    required this.onRenewed,
    super.key,
  });
  final VoidCallback onSubmitted;
  final VoidCallback onRenewed;

  Future<void> _capture(BuildContext context, PharmacyEvidenceSlot slot) async {
    final state = context.read<PharmacyVerificationCubit>().state;
    final session = state.session;
    if (session == null) return;
    final path = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => VerificationCameraScreen(
          slot: slot,
          challengeCode: slot.showChallengeInCamera
              ? session.challengeCode
              : null,
          challengeExpiresAt: slot.showChallengeInCamera
              ? session.challengeExpiresAt
              : null,
        ),
      ),
    );
    if (context.mounted && path != null) {
      await context.read<PharmacyVerificationCubit>().capture(slot, path);
    }
  }

  Future<void> _confirmRenew(
    BuildContext context, {
    required bool missing,
  }) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.pharmacyRenewTitle),
        content: Text(
          missing ? l10n.pharmacyMissingFilesRenew : l10n.pharmacyRenewBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.close),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.pharmacyRenewConfirm),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    final cubit = context.read<PharmacyVerificationCubit>();
    if (confirmed == true) {
      if (await cubit.renew() && context.mounted) onRenewed();
    } else {
      cubit.dismissRenewRequired();
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<PharmacyVerificationCubit, PharmacyVerificationState>(
        listenWhen: (previous, current) =>
            previous.errorCode != current.errorCode ||
            previous.renewRequired != current.renewRequired ||
            previous.status != current.status,
        listener: (context, state) {
          if (state.status == PharmacyVerificationStatus.submitted) {
            onSubmitted();
          } else if (state.renewRequired) {
            _confirmRenew(context, missing: state.errorCode == 'missing_files');
          } else if (state.errorCode != null) {
            AppSnackBar.error(
              context,
              pharmacyErrorMessage(context.l10n, state.errorCode),
            );
          }
        },
        builder: (context, state) {
          final l10n = context.l10n;
          final cubit = context.read<PharmacyVerificationCubit>();
          final session = state.session;
          return ScreenWrapper(
            appBar: AppBar(title: Text(l10n.pharmacyVerificationTitle)),
            bottomNavigationBar: AppButton(
              text: l10n.pharmacySubmitAction,
              isLoading: state.status == PharmacyVerificationStatus.submitting,
              onPressed: state.allUploaded ? cubit.submit : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VerificationStepHeader(
                  currentStep: 3,
                  totalSteps: 3,
                  stepTitle: l10n.pharmacyVerificationStepPhotos,
                  stepIcon: Icons.camera_alt_outlined,
                ),
                ...state.slots.expand((slot) {
                  final text = _slotText(l10n, slot);
                  final upload = state.uploads[slot];
                  return [
                    if (slot == PharmacyEvidenceSlot.facade && session != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          bottom: AppSpacing.md,
                        ),
                        child: VerificationChallengeCard(
                          code: session.challengeCode,
                          expiresAt: session.challengeExpiresAt,
                          instruction: l10n.pharmacyChallengeInstruction,
                          compact: true,
                        ),
                      ),
                    VerificationSlotCard(
                      slot: slot,
                      title: text.$1,
                      description: text.$2,
                      icon: _slotIcon(slot),
                      file: state.files[slot],
                      isUploaded: upload == EvidenceUploadStatus.uploaded,
                      isUploading: upload == EvidenceUploadStatus.uploading,
                      onCapture: () => _capture(context, slot),
                      onUpload: () => cubit.upload(slot),
                    ),
                  ];
                }),
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          );
        },
      );

  (String, String) _slotText(dynamic l10n, PharmacyEvidenceSlot slot) =>
      switch (slot) {
        PharmacyEvidenceSlot.idFront => (
          l10n.pharmacySlotIdFront,
          l10n.pharmacySlotIdFrontBody,
        ),
        PharmacyEvidenceSlot.idBack => (
          l10n.pharmacySlotIdBack,
          l10n.pharmacySlotIdBackBody,
        ),
        PharmacyEvidenceSlot.license => (
          l10n.pharmacySlotLicense,
          l10n.pharmacySlotLicenseBody,
        ),
        PharmacyEvidenceSlot.facade => (
          l10n.pharmacySlotFacade,
          l10n.pharmacySlotFacadeBody,
        ),
        PharmacyEvidenceSlot.authorization => (
          l10n.pharmacySlotAuthorization,
          l10n.pharmacySlotAuthorizationBody,
        ),
      };

  IconData _slotIcon(PharmacyEvidenceSlot slot) => switch (slot) {
    PharmacyEvidenceSlot.idFront => Icons.badge_outlined,
    PharmacyEvidenceSlot.idBack => Icons.flip_to_back_outlined,
    PharmacyEvidenceSlot.license => Icons.description_outlined,
    PharmacyEvidenceSlot.facade => Icons.storefront_outlined,
    PharmacyEvidenceSlot.authorization => Icons.assignment_ind_outlined,
  };
}
