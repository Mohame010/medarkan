import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/core/widgets/app_status_badge.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_owner_entities.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_l10n.dart';

class LegalOwnerRequestSummary extends StatelessWidget {
  const LegalOwnerRequestSummary({required this.request, super.key});

  final LegalOwnerRequest request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  request.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              LegalOwnerStatusBadge(status: request.status),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            request.description,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _InfoChip(
                icon: Icons.balance_outlined,
                label: legalSpecialtyName(context.l10n, request.category),
              ),
              _InfoChip(
                icon: request.urgency == 'urgent'
                    ? Icons.priority_high_rounded
                    : Icons.schedule_outlined,
                label: request.urgency == 'urgent'
                    ? context.l10n.legalUrgent
                    : context.l10n.legalNormal,
              ),
              _InfoChip(
                icon: Icons.attach_file_rounded,
                label: context.l10n.legalOwnerAttachmentCount(
                  request.attachmentCount,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LegalOwnerStatusBadge extends StatelessWidget {
  const LegalOwnerStatusBadge({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (icon, label, tone) = switch (status) {
      'open' => (Icons.schedule_rounded, l10n.legalOwnerStatusOpen, AppTone.primary),
      'matched' => (
        Icons.handshake_outlined,
        l10n.legalOwnerStatusMatched,
        AppTone.gold,
      ),
      'completed' => (
        Icons.check_circle_outline,
        l10n.legalOwnerStatusCompleted,
        AppTone.success,
      ),
      'cancelled' => (
        Icons.cancel_outlined,
        l10n.legalOwnerStatusCancelled,
        AppTone.error,
      ),
      _ => (
        Icons.timer_off_outlined,
        l10n.legalOwnerStatusExpired,
        AppTone.neutral,
      ),
    };
    return AppStatusBadge(label: label, icon: icon, tone: tone);
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: scheme.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.xs),
          Text(label),
        ],
      ),
    );
  }
}
