import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';

class UrgentOwnerIntroCard extends StatelessWidget {
  const UrgentOwnerIntroCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.urgentOwnerSubtitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _Line(Icons.notifications_active_outlined, l10n.urgentOverviewBroadcast),
          _Line(Icons.schedule_outlined, l10n.urgentOverviewWindow),
          _Line(Icons.person_search_outlined, l10n.urgentOverviewChoice),
          _Line(Icons.replay_outlined, l10n.urgentOverviewRefund),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class UrgentOwnerPlanCard extends StatelessWidget {
  const UrgentOwnerPlanCard({
    required this.overview,
    required this.entitlements,
    super.key,
  });

  final UrgentOverview overview;
  final UrgentEntitlements entitlements;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AppSectionCard(
      backgroundColor: scheme.primaryContainer.withAlpha(70),
      borderColor: scheme.primary.withAlpha(60),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppIconBox(
                icon: Icons.workspace_premium_outlined,
                tone: AppTone.primary,
                size: 36,
                iconSize: 20,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  l10n.urgentPlan(
                    l10n.localeName == 'ar'
                        ? entitlements.planNameAr
                        : entitlements.planNameEn,
                  ),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _PlanFact(
            icon: Icons.confirmation_number_outlined,
            text: l10n.urgentIncludedRemaining(entitlements.includedRemaining),
          ),
          const SizedBox(height: AppSpacing.sm),
          _PlanFact(
            icon: Icons.groups_outlined,
            text: l10n.urgentEligibleCount(overview.eligibleCount),
          ),
          if (entitlements.planCode == 'owner_pay_per_request')
            Padding(
              padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
              child: _PlanFact(
                icon: Icons.payments_outlined,
                text: l10n.urgentNoSubscription,
              ),
            ),
          if (overview.averageFirstResponseMinutes != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
              child: _PlanFact(
                icon: Icons.schedule_outlined,
                text: l10n.urgentEtaMinutes(
                  overview.averageFirstResponseMinutes!.round(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PlanFact extends StatelessWidget {
  const _PlanFact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: AppSpacing.sm),
      Expanded(child: Text(text)),
    ],
  );
}
