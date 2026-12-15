import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_legal_consultation.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_l10n.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/legal_owner_request_summary.dart';

class AdminLegalConsultationCard extends StatelessWidget {
  const AdminLegalConsultationCard({
    required this.item,
    required this.isActing,
    required this.proposals,
    required this.isLoadingProposals,
    required this.onLoadProposals,
    required this.onAccept,
    required this.onComplete,
    super.key,
  });

  final AdminLegalConsultation item;
  final bool isActing;
  final List<AdminLegalProposal>? proposals;
  final bool isLoadingProposals;
  final VoidCallback onLoadProposals;
  final VoidCallback onAccept;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final gov = isAr ? item.governorateNameAr : item.governorateNameEn;

    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  item.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              LegalOwnerStatusBadge(status: item.status),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${legalSpecialtyName(l10n, item.category)} · '
            '${item.urgency == 'urgent' ? l10n.legalUrgent : l10n.legalNormal}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(item.description, style: theme.textTheme.bodyMedium),
          const Divider(height: AppSpacing.xl),
          _RequesterInfo(item: item, governorate: gov),
          if (item.proposalsCount > 0) ...[
            const Divider(height: AppSpacing.xl),
            _AdminProposalsSection(
              count: item.proposalsCount,
              proposals: proposals,
              isLoading: isLoadingProposals,
              onLoad: onLoadProposals,
            ),
          ],
          if (item.reviewStars != null) ...[
            const Divider(height: AppSpacing.xl),
            _AdminReviewSection(
              stars: item.reviewStars!,
              comment: item.reviewComment,
            ),
          ],
          if (item.status == 'open' || item.status == 'matched') ...[
            const SizedBox(height: AppSpacing.lg),
            if (item.status == 'open')
              AppButton(
                text: l10n.adminLegalAcceptAction,
                isLoading: isActing,
                onPressed: isActing ? null : onAccept,
              ),
            if (item.status == 'matched')
              AppButton(
                text: l10n.adminLegalCompleteAction,
                isLoading: isActing,
                onPressed: isActing ? null : onComplete,
              ),
          ],
        ],
      ),
    );
  }
}

class _RequesterInfo extends StatelessWidget {
  const _RequesterInfo({required this.item, required this.governorate});

  final AdminLegalConsultation item;
  final String governorate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.adminLegalRequesterTitle,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(item.ownerFullName),
        const SizedBox(height: AppSpacing.xs),
        Directionality(
          textDirection: TextDirection.ltr,
          child: SelectableText(
            item.ownerContactPhone,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          item.pharmacyName == null
              ? governorate
              : '$governorate · ${item.pharmacyName}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _AdminProposalsSection extends StatelessWidget {
  const _AdminProposalsSection({
    required this.count,
    required this.proposals,
    required this.isLoading,
    required this.onLoad,
  });

  final int count;
  final List<AdminLegalProposal>? proposals;
  final bool isLoading;
  final VoidCallback onLoad;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (proposals == null) {
      return OutlinedButton.icon(
        onPressed: isLoading ? null : onLoad,
        icon: isLoading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.people_alt_outlined),
        label: Text('${l10n.legalOwnerProposals} ($count)'),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${l10n.legalOwnerProposals} (${proposals!.length})',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final p in proposals!)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
            child: Container(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${p.consultantFullName} · '
                    '${l10n.legalRateValue(p.ratePiasters ~/ 100)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (p.consultantPhone != null &&
                      p.consultantPhone!.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: SelectableText(p.consultantPhone!),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xs),
                  Text(p.message),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _AdminReviewSection extends StatelessWidget {
  const _AdminReviewSection({required this.stars, this.comment});

  final int stars;
  final String? comment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.adminLegalRatingTitle,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            for (var i = 1; i <= 5; i++)
              Icon(
                i <= stars ? Icons.star_rounded : Icons.star_border_rounded,
                size: 20,
                color: theme.colorScheme.primary,
              ),
            const SizedBox(width: AppSpacing.xs),
            Text('$stars / 5'),
          ],
        ),
        if (comment != null && comment!.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(comment!, style: theme.textTheme.bodyMedium),
        ],
      ],
    );
  }
}
