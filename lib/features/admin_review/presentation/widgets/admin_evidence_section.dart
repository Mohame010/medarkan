import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_state.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_evidence_holder.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_review_l10n.dart';

class AdminEvidenceSection extends StatelessWidget {
  const AdminEvidenceSection({
    required this.slot,
    required this.status,
    required this.holder,
    required this.onRetry,
    this.descriptor = AdminReviewKindDescriptor.practitioner,
    this.challengeCode,
    super.key,
  });

  final AdminEvidenceSlot slot;
  final AdminEvidenceStatus status;
  final AdminEvidenceHolder holder;
  final VoidCallback onRetry;
  final AdminReviewKindDescriptor descriptor;
  final String? challengeCode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bytes = holder.bytesFor(slot);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              adminSlotLabel(l10n, slot),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (slot == descriptor.challengeSlot && challengeCode != null)
              Semantics(
                label: descriptor.kind == AdminReviewKind.pharmacy
                    ? l10n.adminPharmacyChallengeTitle
                    : l10n.adminChallengeTitle,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: SelectableText(
                      challengeCode!,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          elevation: 0,
          clipBehavior: Clip.antiAlias,
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: switch (status) {
              AdminEvidenceStatus.loading => const Center(
                child: CircularProgressIndicator.adaptive(),
              ),
              AdminEvidenceStatus.failed => Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.broken_image_outlined,
                      size: AppSpacing.huge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.adminEvidenceLoadError,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      text: l10n.adminEvidenceRetry,
                      onPressed: onRetry,
                    ),
                  ],
                ),
              ),
              AdminEvidenceStatus.ready when bytes != null => Semantics(
                label: l10n.adminEvidenceZoom,
                image: true,
                child: InteractiveViewer(
                  minScale: 1,
                  maxScale: 5,
                  child: Center(
                    child: Image.memory(
                      bytes,
                      cacheWidth: 1600,
                      fit: BoxFit.contain,
                      gaplessPlayback: false,
                    ),
                  ),
                ),
              ),
              _ => Center(child: Text(l10n.adminEvidenceLoadError)),
            },
          ),
        ),
      ],
    );
  }
}
