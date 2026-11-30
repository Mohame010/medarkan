import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';
import 'package:medarkan/features/jobs/presentation/utils/job_l10n.dart';
import 'package:medarkan/features/jobs/presentation/widgets/seeker_job_card_footer.dart';
import 'package:medarkan/features/jobs/presentation/widgets/seeker_job_card_header.dart';
import 'package:medarkan/features/jobs/presentation/widgets/seeker_job_fact_chip.dart';

class SeekerJobCard extends StatelessWidget {
  const SeekerJobCard({
    required this.job,
    required this.onTap,
    required this.onToggleSaved,
    this.application,
    this.isSaved = false,
    this.isSaving = false,
    this.now,
    super.key,
  });

  final SeekerJob job;
  final VoidCallback onTap;
  final VoidCallback onToggleSaved;
  final MyApplication? application;
  final bool isSaved;
  final bool isSaving;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final location = [
      job.governorateName(language),
      if (job.area != null) job.area!,
    ].join('، ');
    final distance = job.distanceKm == null
        ? null
        : l10n.seekerJobsAboutDistance(
            NumberFormat.decimalPattern(locale).format(job.distanceKm),
          );
    final salary = seekerJobSalary(l10n, job, locale);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final semantics = [
      job.title,
      job.pharmacyName,
      location,
      jobEmploymentLabel(l10n, job.employmentType),
      salary,
      if (distance != null) distance,
    ].join('. ');

    return Semantics(
      button: true,
      label: semantics,
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: BorderSide(
            color: isDark ? AppColors.outlineDark : AppColors.outlineLight,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SeekerJobCardHeader(
                  job: job,
                  isSaved: isSaved,
                  isSaving: isSaving,
                  onToggleSaved: onToggleSaved,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textMutedLight,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        location,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (distance != null) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.surfaceVariantDark
                              : AppColors.softTealContainer,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusFull),
                        ),
                        child: Text(
                          distance,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isDark
                                ? AppColors.primaryTealLight
                                : AppColors.primaryTeal,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    SeekerJobFactChip(
                      icon: Icons.schedule_outlined,
                      label: jobEmploymentLabel(l10n, job.employmentType),
                    ),
                    SeekerJobFactChip(
                      icon: Icons.badge_outlined,
                      label: jobTargetRoleLabel(l10n, job.targetRole),
                    ),
                    if (job.housingProvided)
                      SeekerJobFactChip(
                        icon: Icons.home_outlined,
                        label: l10n.jobHousingLabel,
                      ),
                    if (job.transportAllowance)
                      SeekerJobFactChip(
                        icon: Icons.directions_bus_outlined,
                        label: l10n.jobTransportLabel,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                SeekerJobCardFooter(
                  job: job,
                  salary: salary,
                  application: application,
                  now: now,
                  onTap: onTap,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
