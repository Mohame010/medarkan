import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';

class VerificationStepHeader extends StatelessWidget {
  const VerificationStepHeader({
    required this.currentStep,
    required this.totalSteps,
    required this.stepTitle,
    super.key,
    this.stepIcon = Icons.assignment_outlined,
  });

  final int currentStep;
  final int totalSteps;
  final String stepTitle;
  final IconData stepIcon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: List.generate(totalSteps, (index) {
            final isCompletedOrCurrent = index < currentStep;
            return Expanded(
              child: Container(
                height: 4.0,
                margin: EdgeInsetsDirectional.only(
                  end: index < totalSteps - 1 ? AppSpacing.xs : 0.0,
                ),
                decoration: BoxDecoration(
                  color: isCompletedOrCurrent
                      ? AppColors.primaryTeal
                      : (isDark
                            ? AppColors.outlineDark
                            : AppColors.outlineLight),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 6.0,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.primaryTealDark.withAlpha(50)
                      : AppColors.softTealContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(stepIcon, size: 15.0, color: AppColors.primaryTeal),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        l10n.verificationStepCounter(
                          currentStep,
                          totalSteps,
                          stepTitle,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryTeal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // const SizedBox(width: AppSpacing.sm),
            // Container(
            //   padding: const EdgeInsetsDirectional.symmetric(
            //     horizontal: AppSpacing.md,
            //     vertical: 6.0,
            //   ),
            //   decoration: BoxDecoration(
            //     color: AppColors.guildGoldContainer,
            //     borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            //     border: Border.all(
            //       color: AppColors.guildGoldBorder,
            //       width: 1.0,
            //     ),
            //   ),
            //   child: Row(
            //     mainAxisSize: MainAxisSize.min,
            //     children: [
            //       const Icon(
            //         Icons.verified_outlined,
            //         size: 14.0,
            //         color: AppColors.guildGoldText,
            //       ),
            //       const SizedBox(width: AppSpacing.xs),
            //       Text(
            //         l10n.verificationBadgeVerified,
            //         style: const TextStyle(
            //           fontSize: 11.0,
            //           fontWeight: FontWeight.w700,
            //           color: AppColors.guildGoldText,
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}
