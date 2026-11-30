import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_verification_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_verification_state.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_card.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_step_header.dart';

class PharmacyVerificationIntroScreen extends StatelessWidget {
  const PharmacyVerificationIntroScreen({required this.onNext, super.key});
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PharmacyVerificationCubit, PharmacyVerificationState>(
        buildWhen: (previous, current) => previous.consent != current.consent,
        builder: (context, state) {
          final l10n = context.l10n;
          return ScreenWrapper(
            appBar: AppBar(title: Text(l10n.pharmacyVerificationTitle)),
            bottomNavigationBar: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!state.consent)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      bottom: AppSpacing.sm,
                    ),
                    child: Text(
                      l10n.pharmacyErrorConsent,
                      textAlign: TextAlign.center,
                    ),
                  ),
                AppButton(
                  text: l10n.verificationContinue,
                  onPressed: state.consent ? onNext : null,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VerificationStepHeader(
                  currentStep: 1,
                  totalSteps: 3,
                  stepTitle: l10n.pharmacyVerificationStepIntro,
                  stepIcon: Icons.policy_outlined,
                ),
                VerificationCard(
                  title: l10n.pharmacyVerificationIntroTitle,
                  icon: Icons.local_pharmacy_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.pharmacyVerificationIntroBody),
                      const SizedBox(height: AppSpacing.md),
                      Text(l10n.pharmacyVerificationFourPhotos),
                      const SizedBox(height: AppSpacing.sm),
                      Text(l10n.pharmacyVerificationFivePhotos),
                      const SizedBox(height: AppSpacing.sm),
                      Text(l10n.pharmacyVerificationDuration),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                VerificationCard(
                  title: l10n.verificationConsentTitle,
                  icon: Icons.privacy_tip_outlined,
                  child: Column(
                    children: [
                      CheckboxListTile(
                        value: state.consent,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(l10n.pharmacyVerificationConsent),
                        onChanged: (value) => context
                            .read<PharmacyVerificationCubit>()
                            .setConsent(value ?? false),
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                          onPressed: () => showDialog<void>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: Text(l10n.verificationPrivacyDialogTitle),
                              content: SingleChildScrollView(
                                child: Text(
                                  l10n.verificationPrivacyDialogContent,
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(dialogContext),
                                  child: Text(l10n.close),
                                ),
                              ],
                            ),
                          ),
                          child: Text(l10n.verificationPrivacyLink),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
}
