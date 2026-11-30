import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/features/jobs/domain/entities/job.dart';
import 'package:medarkan/features/jobs/presentation/utils/job_l10n.dart';
import 'package:medarkan/features/jobs/presentation/widgets/job_facts_card.dart';
import 'package:medarkan/features/jobs/presentation/widgets/job_status_chip.dart';
import 'package:medarkan/features/jobs/presentation/widgets/seeker_job_fact_chip.dart';

class JobDetailsContent extends StatelessWidget {
  const JobDetailsContent({required this.job, super.key});

  final Job job;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = job.displayStatus(DateTime.now());
    final locale = Localizations.localeOf(context).toLanguageTag();
    final currency = NumberFormat.decimalPattern(locale);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.jobDetailsTitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  JobStatusChip(status: status),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              for (final reason in _visibilityReasons(l10n, status)) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        reason,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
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
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Icon(
                    Icons.schedule_outlined,
                    size: 15,
                    color: scheme.onSurfaceVariant,
                  ),
                  if (job.createdAt != null)
                    Text(
                      l10n.jobsCreatedLabel(
                        DateFormat.yMMMd(locale)
                            .format(job.createdAt!.toLocal()),
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  Text(
                    l10n.jobsExpiresLabel(
                      DateFormat.yMMMd(locale).format(job.expiresAt.toLocal()),
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        JobFactsCard(
          rows: [
            (l10n.jobTargetRoleLabel, jobTargetRoleLabel(l10n, job.targetRole)),
            (
              l10n.jobEmploymentTypeLabel,
              jobEmploymentLabel(l10n, job.employmentType),
            ),
            if (job.area != null) (l10n.jobPublicAreaLabel, job.area!),
            if (job.salaryMinPiasters != null)
              (
                l10n.jobSalaryMinimumLabel,
                currency.format(job.salaryMinPiasters! ~/ 100),
              ),
            if (job.salaryMaxPiasters != null)
              (
                l10n.jobSalaryMaximumLabel,
                currency.format(job.salaryMaxPiasters! ~/ 100),
              ),
            if (job.salaryPeriod != null)
              (
                l10n.jobSalaryPeriodLabel,
                job.salaryPeriod == 'month'
                    ? l10n.jobSalaryMonth
                    : l10n.jobSalaryShift,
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
            job.description,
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
        const SizedBox(height: AppSpacing.huge),
      ],
    );
  }

  List<String> _visibilityReasons(
    AppLocalizations l10n,
    JobDisplayStatus status,
  ) {
    final reasons = <String>[];
    if (status == JobDisplayStatus.expired) {
      reasons.add(l10n.jobVisibilityExpired);
    } else if (status == JobDisplayStatus.closed) {
      reasons.add(l10n.jobVisibilityClosed);
    }
    if (!job.pharmacyVerified) {
      reasons.add(l10n.jobVisibilityPharmacyUnverified);
    }
    if (!job.pharmacyLocationSet) {
      reasons.add(l10n.jobVisibilityLocationMissing);
    }
    if (reasons.isEmpty) reasons.add(l10n.jobVisibilityVisible);
    return reasons;
  }
}
