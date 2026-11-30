import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/jobs/domain/entities/job.dart';
import 'package:medarkan/features/jobs/presentation/utils/job_l10n.dart';

class JobStatusChip extends StatelessWidget {
  const JobStatusChip({required this.status, super.key});
  final JobDisplayStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final (icon, background, foreground, border) = switch (status) {
      JobDisplayStatus.open => (
        Icons.check_circle_outline_rounded,
        isDark ? AppColors.surfaceVariantDark : AppColors.softTealContainer,
        isDark ? AppColors.primaryTealLight : AppColors.primaryTealDark,
        AppColors.primaryTeal.withAlpha(80),
      ),
      JobDisplayStatus.closed => (
        Icons.block_outlined,
        isDark ? AppColors.surfaceVariantDark : AppColors.errorContainer,
        AppColors.error,
        AppColors.error.withAlpha(80),
      ),
      JobDisplayStatus.expired => (
        Icons.schedule_outlined,
        isDark ? AppColors.surfaceVariantDark : AppColors.tagBackground,
        isDark ? AppColors.textSecondaryDark : AppColors.tagText,
        AppColors.tagBorder,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: AppSpacing.xs),
          Text(
            jobStatusLabel(context.l10n, status),
            style: theme.textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
