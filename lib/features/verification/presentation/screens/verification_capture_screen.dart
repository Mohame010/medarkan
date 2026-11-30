import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/presentation/cubit/verification_capture_cubit.dart';
import 'package:medarkan/features/verification/presentation/screens/verification_camera_screen.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_card.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_challenge_card.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_slot_card.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_step_header.dart';

class VerificationCaptureScreen extends StatefulWidget {
  const VerificationCaptureScreen({required this.onSubmitted, super.key});

  final VoidCallback onSubmitted;

  @override
  State<VerificationCaptureScreen> createState() =>
      _VerificationCaptureScreenState();
}

class _VerificationCaptureScreenState extends State<VerificationCaptureScreen> {
  bool _startingSelfie = false;

  String _startErrorMessage(String code) => switch (code) {
    'too_many_attempts' => context.l10n.errorRateLimit,
    'invalid_registration_number' => context.l10n.errorInvalidLicenseNumber,
    'invalid_expiry' => context.l10n.validationYearInvalid,
    'unknown_reference' => context.l10n.validationRequiredField,
    'request_pending' => context.l10n.badgePending,
    _ => context.l10n.unexpectedError,
  };

  Future<void> _startSelfie() async {
    if (_startingSelfie) return;
    final capture = context.read<VerificationCaptureCubit>();
    var ready = capture.state;
    setState(() => _startingSelfie = true);
    try {
      if (ready is! VerificationCaptureReady ||
          !DateTime.now().isBefore(ready.request.challengeExpiresAt)) {
        final error = await capture.startChallenge();
        if (!mounted) return;
        if (error != null) {
          AppSnackBar.error(context, _startErrorMessage(error));
          return;
        }
        ready = capture.state;
        if (ready is! VerificationCaptureReady) return;
      }

      final active = ready;
      final path = await Navigator.of(context).push<String>(
        MaterialPageRoute(
          builder: (_) => VerificationCameraScreen(
            slot: VerificationSlot.selfie,
            challengeCode: active.request.challengeCode,
            challengeExpiresAt: active.request.challengeExpiresAt,
          ),
        ),
      );
      if (!mounted) return;
      if (path != null) {
        await capture.captureSlot(VerificationSlot.selfie, path);
      } else if (!DateTime.now().isBefore(active.request.challengeExpiresAt)) {
        _showExpiredDialog();
      }
    } finally {
      if (mounted) setState(() => _startingSelfie = false);
    }
  }

  Future<void> _captureDocument(VerificationSlot slot) async {
    final state = context.read<VerificationCaptureCubit>().state;
    final ready = state is VerificationCaptureReady ? state : null;
    final path = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => VerificationCameraScreen(
          slot: slot,
          challengeCode: slot.showChallengeInCamera
              ? ready?.request.challengeCode
              : null,
          challengeExpiresAt: slot.showChallengeInCamera
              ? ready?.request.challengeExpiresAt
              : null,
        ),
      ),
    );
    if (mounted && path != null) {
      await context.read<VerificationCaptureCubit>().captureSlot(slot, path);
    }
  }

  void _showExpiredDialog() {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.verificationSessionExpired),
        content: Text(l10n.verificationSessionExpiredDetails),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.close),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _startSelfie();
            },
            child: Text(l10n.verificationCodeRenewButton),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocConsumer<VerificationCaptureCubit, VerificationCaptureState>(
      listener: (context, state) {
        if (state is VerificationCaptureSubmitted) widget.onSubmitted();
        if (state is VerificationCaptureReady && state.errorCode != null) {
          if (state.errorCode == 'challenge_expired') {
            _showExpiredDialog();
          } else {
            AppSnackBar.error(
              context,
              state.errorCode == 'storage_forbidden'
                  ? l10n.verificationUploadDenied
                  : state.errorCode == 'image_too_large'
                  ? l10n.verificationImageTooLarge
                  : l10n.unexpectedError,
            );
          }
        }
      },
      builder: (context, state) {
        if (state is! VerificationCaptureReady &&
            state is! VerificationCaptureAwaitingSelfie) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final ready = state is VerificationCaptureReady ? state : null;
        final allSlots = ready == null
            ? const [VerificationSlot.selfie]
            : VerificationSlot.forDocument(ready.request.documentType);
        final slots = ready != null
            ? [
                VerificationSlot.selfie,
                ...allSlots.where((s) => s != VerificationSlot.selfie),
              ]
            : [VerificationSlot.selfie];
        final capture = context.read<VerificationCaptureCubit>();
        final allUploaded =
            ready != null && ready.uploaded.length == allSlots.length;

        return ScreenWrapper(
          backgroundColor: isDark
              ? AppColors.backgroundDark
              : AppColors.backgroundLight,
          appBar: AppBar(title: Text(l10n.verificationTitle)),
          bottomNavigationBar: AppButton(
            text: l10n.verificationSubmitButton,
            onPressed: allUploaded ? capture.submit : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              VerificationStepHeader(
                currentStep: 3,
                totalSteps: 3,
                stepTitle: l10n.verificationStep4Title,
                stepIcon: Icons.camera_alt_outlined,
              ),
              VerificationCard(
                title: l10n.verificationCaptureCardTitle,
                icon: Icons.document_scanner_outlined,
                child: Text(
                  ready != null
                      ? l10n.verificationCaptureInstruction
                      : l10n.verificationSelfieStartInstruction,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                ),
              ),
              if (ready != null) ...[
                const SizedBox(height: AppSpacing.lg),
                VerificationChallengeCard(
                  code: ready.request.challengeCode,
                  expiresAt: ready.request.challengeExpiresAt,
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              if (_startingSelfie) const LinearProgressIndicator(),
              ...slots.map(
                (slot) => VerificationSlotCard(
                  slot: slot,
                  file: ready?.files[slot],
                  isUploaded: ready?.uploaded.contains(slot) ?? false,
                  isUploading: ready?.uploading.contains(slot) ?? false,
                  hasUploadError:
                      ready?.failedUploads.contains(slot) ?? false,
                  onCapture: slot == VerificationSlot.selfie
                      ? _startSelfie
                      : () => _captureDocument(slot),
                  onUpload: () => capture.uploadSlot(slot),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
