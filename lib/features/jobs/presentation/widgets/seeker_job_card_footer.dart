import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';
import 'package:medarkan/features/jobs/presentation/utils/job_l10n.dart';

class SeekerJobCardFooter extends StatelessWidget {
  const SeekerJobCardFooter({
    required this.job,
    required this.salary,
    required this.onTap,
    this.application,
    this.now,
    super.key,
  });

  final SeekerJob job;
  final String salary;
  final VoidCallback onTap;
  final MyApplication? application;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.surfaceVariantDark
                : AppColors.softTealContainer.withAlpha(120),
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  salary,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: isDark
                        ? AppColors.primaryTealLight
                        : AppColors.primaryTealDark,
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                seekerJobRelativeTime(
                  l10n,
                  job.createdAt,
                  now ?? DateTime.now(),
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textMutedLight,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 44,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              backgroundColor: isDark
                  ? theme.colorScheme.primary
                  : AppColors.primaryTeal,
            ),
            onPressed: onTap,
            icon: Icon(
              application == null
                  ? Icons.send_rounded
                  : Icons.assignment_turned_in_outlined,
              size: 18,
            ),
            label: Text(
              application == null
                  ? l10n.applicationsApplyAction
                  : l10n.applicationsAppliedAction,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}
