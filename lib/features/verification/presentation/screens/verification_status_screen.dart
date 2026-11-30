import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/verification/presentation/cubit/verification_status_cubit.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_card.dart';
import 'package:medarkan/features/verification/presentation/utils/verification_reason_l10n.dart';

class VerificationStatusScreen extends StatelessWidget {
  const VerificationStatusScreen({
    required this.onDraft,
    required this.onRestart,
    super.key,
  });

  final VoidCallback onDraft;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocBuilder<VerificationStatusCubit, VerificationStatusState>(
      builder: (context, state) {
        if (state is VerificationStatusLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (state is VerificationStatusFailure) {
          return ScreenWrapper(
            child: Center(
              child: Text(state.code, style: theme.textTheme.bodyLarge),
            ),
          );
        }

        final request = (state as VerificationStatusLoaded).request;
        if (request == null || request.isDraft) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              onDraft();
            }
          });
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final status = request.status;
        if (status == 'approved') {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              context.go(AppRoutes.home);
            }
          });
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final isPending = status == 'pending';
        final isResubmission = status == 'needs_resubmission';
        final showReason = shouldShowVerificationReason(status);

        final icon = isPending
            ? Icons.access_time_rounded
            : (isResubmission
                  ? Icons.warning_amber_rounded
                  : Icons.cancel_outlined);

        final iconColor = isPending
            ? AppColors.primaryTeal
            : (isResubmission ? AppColors.guildGoldText : AppColors.error);

        final iconBgColor = isPending
            ? AppColors.softTealContainer
            : (isResubmission
                  ? AppColors.guildGoldContainer
                  : AppColors.errorContainer);

        final title = isPending
            ? l10n.verificationStatusPendingTitle
            : (isResubmission
                  ? l10n.verificationStatusResubmitTitle
                  : l10n.verificationStatusRejectedTitle);

        final desc = isPending
            ? l10n.verificationStatusPendingDesc
            : (isResubmission
                  ? l10n.verificationStatusResubmitDesc
                  : l10n.verificationStatusRejectedDesc);

        return ScreenWrapper(
          backgroundColor: isDark
              ? AppColors.backgroundDark
              : AppColors.backgroundLight,
          appBar: AppBar(
            title: Text(l10n.verificationStatusTitle),
            centerTitle: false,
          ),
          bottomNavigationBar: AppButton(
            text: isPending
                ? l10n.verificationBackToHome
                : l10n.verificationStatusRestartButton,
            onPressed: isPending
                ? () => context.canPop()
                      ? context.pop()
                      : context.go(AppRoutes.home)
                : onRestart,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.md),
              VerificationCard(
                child: Column(
                  children: [
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      width: 72.0,
                      height: 72.0,
                      decoration: BoxDecoration(
                        color: iconBgColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 38.0, color: iconColor),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      desc,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        height: 1.5,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                    if (showReason) ...[
                      const SizedBox(height: AppSpacing.xxl),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          l10n.verificationReasonTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          verificationReasonMessage(l10n, request.reasonCode),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          l10n.verificationOutcomeNextTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          l10n.verificationOutcomeNextBody,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
