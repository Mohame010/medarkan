import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/plans/domain/entities/plan_entities.dart';

class ActivePlanCard extends StatelessWidget {
  const ActivePlanCard({required this.subscription, super.key});

  final ActivePlanSubscription subscription;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final endDate = DateFormat.yMMMd(
      l10n.localeName,
    ).format(subscription.endsAt);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: theme.colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.workspace_premium_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    isArabic ? subscription.nameAr : subscription.nameEn,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.planEndsOn(endDate),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (subscription.applicationsLimit > 0)
              _PlanUsageRow(
                icon: Icons.send_outlined,
                label: l10n.planApplicationsUsage(
                  subscription.applicationsUsed,
                  subscription.applicationsLimit,
                ),
                used: subscription.applicationsUsed,
                total: subscription.applicationsLimit,
              ),
            if (subscription.urgentLimit > 0)
              _PlanUsageRow(
                icon: Icons.bolt_outlined,
                label: l10n.planUrgentUsage(
                  subscription.urgentUsed,
                  subscription.urgentLimit,
                ),
                used: subscription.urgentUsed,
                total: subscription.urgentLimit,
              ),
            if (subscription.proposalsLimit > 0)
              _PlanUsageRow(
                icon: Icons.gavel_outlined,
                label: l10n.planProposalsUsage(
                  subscription.proposalsUsed,
                  subscription.proposalsLimit,
                ),
                used: subscription.proposalsUsed,
                total: subscription.proposalsLimit,
              ),
            if (subscription.legalConsultationsLimit > 0)
              _PlanUsageRow(
                icon: Icons.support_agent_outlined,
                label: l10n.planConsultationsUsage(
                  subscription.legalConsultationsUsed,
                  subscription.legalConsultationsLimit,
                ),
                used: subscription.legalConsultationsUsed,
                total: subscription.legalConsultationsLimit,
              ),
          ],
        ),
      ),
    );
  }
}

class _PlanUsageRow extends StatelessWidget {
  const _PlanUsageRow({
    required this.icon,
    required this.label,
    required this.used,
    required this.total,
  });

  final IconData icon;
  final String label;
  final int used;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = total == 0 ? 0.0 : (used / total).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: AppSpacing.xl, color: theme.colorScheme.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(label, style: theme.textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.xs),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: AppSpacing.xs,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
