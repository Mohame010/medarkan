import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';

class AdminDecisionBar extends StatelessWidget {
  const AdminDecisionBar({
    required this.canApprove,
    required this.isSubmitting,
    required this.onApprove,
    required this.onResubmit,
    required this.onReject,
    this.descriptor = AdminReviewKindDescriptor.practitioner,
    super.key,
  });

  final bool canApprove;
  final bool isSubmitting;
  final VoidCallback onApprove;
  final VoidCallback onResubmit;
  final VoidCallback onReject;
  final AdminReviewKindDescriptor descriptor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppButton(
            text: l10n.adminApprove,
            isLoading: isSubmitting,
            onPressed: canApprove && !isSubmitting ? onApprove : null,
          ),
          if (!canApprove) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              descriptor.kind == AdminReviewKind.pharmacy
                  ? l10n.adminPharmacyApproveDisabledHelp
                  : l10n.adminApproveDisabledHelp,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: isSubmitting ? null : onResubmit,
              child: Text(l10n.adminRequestResubmission),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: isSubmitting ? null : onReject,
              child: Text(l10n.adminReject),
            ),
          ),
        ],
      ),
    );
  }
}
