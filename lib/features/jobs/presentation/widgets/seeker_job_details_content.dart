import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';
import 'package:medarkan/features/jobs/presentation/utils/job_l10n.dart';
import 'package:medarkan/features/jobs/presentation/widgets/job_facts_card.dart';
import 'package:medarkan/features/jobs/presentation/widgets/seeker_job_fact_chip.dart';

class SeekerJobDetailsContent extends StatelessWidget {
  const SeekerJobDetailsContent({required this.job, super.key});

  final SeekerJob job;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final language = Localizations.localeOf(context).languageCode;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.yMMMd(locale);
    final location = [
      job.governorateName(language),
      if (job.area != null) job.area!,
      if (job.streetOrNeighborhood != null) job.streetOrNeighborhood!,
    ].join('، ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppIconBox(
                    icon: Icons.local_pharmacy_outlined,
                    tone: AppTone.primary,
                    size: AppSpacing.huge,
                    iconSize: 24,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          job.pharmacyName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      location,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withAlpha(110),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.jobSalarySectionTitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      seekerJobSalary(l10n, job, locale),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (job.questions.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxl),
          Text(
            l10n.jobQuestionsSectionTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < job.questions.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.help_outline,
                        size: 20,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: Text(job.questions[i].text)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xxl),
        JobFactsCard(
          rows: [
            (l10n.seekerJobLocationLabel, location),
            (
              l10n.jobEmploymentTypeLabel,
              jobEmploymentLabel(l10n, job.employmentType),
            ),
            (l10n.jobTargetRoleLabel, jobTargetRoleLabel(l10n, job.targetRole)),
            if (job.createdAt != null)
              (
                l10n.seekerJobPostedLabel,
                date.format(job.createdAt!.toLocal()),
              ),
            (l10n.seekerJobExpiresLabel, date.format(job.expiresAt.toLocal())),
            if (job.distanceKm != null)
              (
                l10n.seekerJobsDistanceLabel,
                l10n.seekerJobsAboutDistance(
                  NumberFormat.decimalPattern(locale).format(job.distanceKm),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxl),
        Text(
          l10n.jobDescriptionLabel,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSectionCard(
          child: SelectableText(
            job.description ?? '',
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        Text(
          l10n.jobBenefitsTitle,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (!job.housingProvided && !job.transportAllowance)
          Text(
            l10n.jobNoBenefits,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          )
        else
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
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
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }
}
