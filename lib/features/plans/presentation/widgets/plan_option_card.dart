import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/plans/domain/entities/plan_entities.dart';
import 'package:medarkan/features/plans/presentation/widgets/plan_feature_row.dart';

class PlanOptionCard extends StatelessWidget {
  const PlanOptionCard({
    required this.plan,
    required this.isLoading,
    required this.onSelect,
    super.key,
  });

  final PlanOption plan;
  final bool isLoading;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final price = NumberFormat.decimalPattern(
      l10n.localeName,
    ).format(plan.pricePiasters / 100);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    isArabic ? plan.nameAr : plan.nameEn,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  l10n.planPrice(price),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.planDurationDays(plan.durationDays),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (plan.applicationsIncluded > 0)
              PlanFeatureRow(
                icon: Icons.send_outlined,
                label: l10n.planApplicationsFeature(plan.applicationsIncluded),
              ),
            if (plan.urgentIncluded > 0)
              PlanFeatureRow(
                icon: Icons.bolt_outlined,
                label: l10n.planUrgentFeature(plan.urgentIncluded),
              ),
            if (plan.proposalsIncluded > 0)
              PlanFeatureRow(
                icon: Icons.gavel_outlined,
                label: l10n.planProposalsFeature(plan.proposalsIncluded),
              ),
            if (plan.legalConsultationsIncluded > 0)
              PlanFeatureRow(
                icon: Icons.support_agent_outlined,
                label: l10n.planConsultationsFeature(
                  plan.legalConsultationsIncluded,
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton(
              onPressed: isLoading ? null : onSelect,
              child: isLoading
                  ? const SizedBox.square(
                      dimension: AppSpacing.xl,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.plansSubscribe),
            ),
          ],
        ),
      ),
    );
  }
}
