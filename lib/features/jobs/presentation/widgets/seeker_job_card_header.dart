import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';

class SeekerJobCardHeader extends StatelessWidget {
  const SeekerJobCardHeader({
    required this.job,
    required this.isSaved,
    required this.isSaving,
    required this.onToggleSaved,
    super.key,
  });

  final SeekerJob job;
  final bool isSaved;
  final bool isSaving;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.surfaceVariantDark
                : AppColors.softTealContainer,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: Icon(
            Icons.local_pharmacy_outlined,
            color: isDark ? AppColors.primaryTealLight : AppColors.primaryTeal,
            size: 22,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                job.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                job.pharmacyName,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: isSaved
              ? context.l10n.savedJobsRemoveAction
              : context.l10n.savedJobsSaveAction,
          onPressed: isSaving ? null : onToggleSaved,
          icon: isSaving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isSaved
                      ? (isDark ? AppColors.guildGold : AppColors.primaryTeal)
                      : (isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textMutedLight),
                ),
        ),
      ],
    );
  }
}
