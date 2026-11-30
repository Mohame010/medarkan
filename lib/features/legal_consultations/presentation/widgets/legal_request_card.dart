import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_consultant_entities.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_l10n.dart';

class LegalRequestCard extends StatelessWidget {
  const LegalRequestCard({required this.item, this.description, super.key});

  final LegalRequestSummary item;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pharmacy = item.pharmacyName?.trim();

    return AppSectionCard(
      onTap: () => context.push(AppRoutes.legalRequestLocation(item.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                item.isUrgent
                    ? Icons.priority_high_rounded
                    : Icons.balance_outlined,
                color: item.isUrgent ? scheme.error : scheme.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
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
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Chip(
                visualDensity: VisualDensity.compact,
                avatar: Icon(
                  item.isUrgent
                      ? Icons.priority_high_rounded
                      : Icons.schedule_outlined,
                  size: 18,
                ),
                label: Text(
                  item.isUrgent
                      ? context.l10n.legalUrgent
                      : context.l10n.legalNormal,
                ),
              ),
              Chip(
                visualDensity: VisualDensity.compact,
                avatar: const Icon(Icons.balance_outlined, size: 18),
                label: Text(legalSpecialtyName(context.l10n, item.category)),
              ),
            ],
          ),
          if (description != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              description!,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () =>
                    context.push(AppRoutes.legalRequestLocation(item.id)),
                child: Text(context.l10n.homeSectionViewAll),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  DateFormat.yMMMd(
                    Localizations.localeOf(context).languageCode,
                  ).add_jm().format(item.publishedAt.toLocal()),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                width: 150,
                child: AppButton(
                  text: item.isDirect
                      ? context.l10n.legalAccept
                      : context.l10n.legalSendProposal,
                  onPressed: () =>
                      context.push(AppRoutes.legalRequestLocation(item.id)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
