import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_owner_entities.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_owner_cubits.dart';

class LegalOwnerProposalCard extends StatelessWidget {
  const LegalOwnerProposalCard({
    required this.proposal,
    required this.onChoose,
    required this.onShortlist,
    super.key,
  });

  final LegalOwnerProposal proposal;
  final VoidCallback? onChoose;
  final VoidCallback? onShortlist;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                foregroundColor: scheme.onPrimaryContainer,
                child: Text(
                  proposal.fullName.trim().isEmpty
                      ? '؟'
                      : proposal.fullName.trim().characters.first,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      proposal.fullName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.xs,
                      children: [
                        Text(
                          '${proposal.years} ${context.l10n.legalOwnerYears}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        if (proposal.ratingCount == 0)
                          Text(
                            context.l10n.legalNoRatings,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          )
                        else ...[
                          Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: scheme.primary,
                          ),
                          Text(
                            '${proposal.ratingAvg.toStringAsFixed(1)} (${proposal.ratingCount})',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _ProposalStatusChip(status: proposal.status),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            proposal.message,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            context.l10n.legalRateValue(proposal.ratePiasters ~/ 100),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.primary,
            ),
          ),
          if (onChoose != null || onShortlist != null) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                if (onShortlist != null) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onShortlist,
                      child: Text(context.l10n.legalOwnerShortlist),
                    ),
                  ),
                  if (onChoose != null) const SizedBox(width: AppSpacing.sm),
                ],
                if (onChoose != null)
                  Expanded(
                    child: FilledButton(
                      onPressed: onChoose,
                      child: Text(context.l10n.legalOwnerChoose),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ProposalStatusChip extends StatelessWidget {
  const _ProposalStatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, icon) = switch (status) {
      'submitted' => (context.l10n.legalStatusSubmitted, Icons.schedule),
      'shortlisted' => (
        context.l10n.legalStatusShortlisted,
        Icons.star_outline_rounded,
      ),
      'chosen' => (
        context.l10n.legalStatusChosen,
        Icons.check_circle_outline_rounded,
      ),
      'rejected' => (
        context.l10n.legalStatusRejected,
        Icons.cancel_outlined,
      ),
      'withdrawn' => (
        context.l10n.legalStatusWithdrawn,
        Icons.undo_rounded,
      ),
      'declined' => (
        context.l10n.legalStatusDeclined,
        Icons.block_outlined,
      ),
      _ => (status, Icons.info_outline_rounded),
    };
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}

class LegalOwnerEmptyProposals extends StatelessWidget {
  const LegalOwnerEmptyProposals({super.key});

  @override
  Widget build(BuildContext context) => AppSectionCard(
    padding: const EdgeInsetsDirectional.all(AppSpacing.xxl),
    child: Column(
      children: [
        Icon(
          Icons.hourglass_empty_rounded,
          size: AppSpacing.huge,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          context.l10n.legalOwnerProposalsEmpty,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    ),
  );
}

class LegalOwnerReviewForm extends StatefulWidget {
  const LegalOwnerReviewForm({required this.cubit, super.key});

  final LegalOwnerRequestDetailsCubit cubit;

  @override
  State<LegalOwnerReviewForm> createState() => _LegalOwnerReviewFormState();
}

class _LegalOwnerReviewFormState extends State<LegalOwnerReviewForm> {
  int _stars = 0;
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppSectionCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.legalOwnerReviewTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            for (var star = 1; star <= 5; star++)
              IconButton(
                tooltip: '$star',
                onPressed: () => setState(() => _stars = star),
                icon: Icon(
                  star <= _stars ? Icons.star_rounded : Icons.star_border,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _comment,
          maxLength: 800,
          minLines: 3,
          maxLines: 5,
          decoration: InputDecoration(
            labelText: context.l10n.legalOwnerReviewComment,
            helperText: context.l10n.legalOwnerPrivacyWarning,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          text: context.l10n.legalOwnerSubmitReview,
          onPressed: _stars == 0
              ? null
              : () => widget.cubit.review(_stars, _comment.text),
        ),
      ],
    ),
  );
}
