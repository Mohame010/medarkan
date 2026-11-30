import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_consultant_entities.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_l10n.dart';

class ConsultantProposalBalanceCard extends StatelessWidget {
  const ConsultantProposalBalanceCard({required this.entitlement, super.key});

  final ConsultantEntitlements entitlement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reset = entitlement.freeResetsAt == null
        ? context.l10n.legalResetNotApplicable
        : MaterialLocalizations.of(
            context,
          ).formatMediumDate(entitlement.freeResetsAt!.toLocal());

    return AppSectionCard(
      backgroundColor: scheme.primaryContainer,
      borderColor: scheme.primary.withAlpha(50),
      onTap: () => context.push(AppRoutes.consultantProfile),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AppIconBox(
                icon: Icons.workspace_premium_outlined,
                tone: AppTone.primary,
                size: 40,
                iconSize: 20,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  context.l10n.legalEntitlementsTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              Icon(
                Icons.navigate_next_rounded,
                color: scheme.onPrimaryContainer,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            context.l10n.legalTotalRemaining(
              entitlement.freeRemaining + entitlement.subscriptionRemaining,
            ),
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          LinearProgressIndicator(
            value: entitlement.freeLimit == 0
                ? 0
                : ((entitlement.freeLimit - entitlement.freeRemaining) /
                          entitlement.freeLimit)
                      .clamp(0.0, 1.0),
            minHeight: AppSpacing.sm,
            borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            context.l10n.legalFreeQuota(
              entitlement.freeRemaining,
              entitlement.freeLimit,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(context.l10n.legalFreeReset(reset)),
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.l10n.legalSubscriptionRemaining(
              entitlement.subscriptionRemaining,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              context.l10n.legalViewPlans,
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ConsultantConsultationCard extends StatelessWidget {
  const ConsultantConsultationCard({required this.request, super.key});

  final LegalRequestSummary request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pharmacy = request.pharmacyName?.trim();
    final description = request.description;

    return AppSectionCard(
      onTap: () => context.push(AppRoutes.legalRequestLocation(request.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                request.isUrgent
                    ? Icons.priority_high_rounded
                    : Icons.balance_outlined,
                color: request.isUrgent ? scheme.error : scheme.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  request.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                Icons.navigate_next_rounded,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            context.l10n.legalPharmacyLabel(
              pharmacy == null || pharmacy.isEmpty
                  ? context.l10n.legalConsultationPharmacyFallback
                  : pharmacy,
            ),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            legalSpecialtyName(context.l10n, request.category),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (description != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ConsultantShortcutCard extends StatelessWidget {
  const ConsultantShortcutCard({
    required this.icon,
    required this.title,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppSectionCard(
      onTap: onTap,
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Icon(
            Icons.navigate_next_rounded,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
