import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_decision.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_reason.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_review_l10n.dart';

Future<AdminReviewReason?> showAdminReasonSheet(
  BuildContext context,
  AdminReviewKindDescriptor descriptor,
) => showModalBottomSheet<AdminReviewReason>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (sheetContext) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
      ),
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Text(
              sheetContext.l10n.adminChooseReason,
              style: Theme.of(sheetContext).textTheme.titleLarge,
            ),
          ),
          RadioGroup<AdminReviewReason>(
            groupValue: null,
            onChanged: (reason) {
              if (reason != null) Navigator.of(sheetContext).pop(reason);
            },
            child: Column(
              children: [
                for (final reason in descriptor.reasons)
                  RadioListTile<AdminReviewReason>(
                    value: reason,
                    title: Text(adminReasonLabel(sheetContext.l10n, reason)),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  ),
);

Future<bool?> showAdminDecisionConfirmation(
  BuildContext context,
  AdminDecision decision,
  AdminReviewReason? reason,
) => showDialog<bool>(
  context: context,
  builder: (dialogContext) {
    final l10n = dialogContext.l10n;
    final message = switch (decision) {
      AdminDecision.approve => l10n.adminConfirmApprove,
      AdminDecision.needsResubmission => l10n.adminConfirmResubmit,
      AdminDecision.reject => l10n.adminConfirmReject,
    };
    return AlertDialog(
      title: Text(l10n.adminConfirmDecision),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message),
          if (reason != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              adminReasonLabel(l10n, reason),
              style: Theme.of(
                dialogContext,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.close),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(adminDecisionLabel(l10n, decision)),
        ),
      ],
    );
  },
);

Future<bool?> showPharmacyApprovalWarning(
  BuildContext context, {
  required int duplicateClaimsCount,
  required bool licenseAlreadyVerified,
}) => showDialog<bool>(
  context: context,
  builder: (dialogContext) {
    final l10n = dialogContext.l10n;
    return AlertDialog(
      title: Text(l10n.adminPharmacyApproveWarningTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (licenseAlreadyVerified)
            Text(l10n.adminPharmacyApproveVerifiedWarning),
          if (licenseAlreadyVerified && duplicateClaimsCount > 0)
            const SizedBox(height: AppSpacing.md),
          if (duplicateClaimsCount > 0)
            Text(
              l10n.adminPharmacyApproveDuplicateWarning(duplicateClaimsCount),
            ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.adminPharmacyApproveWarningBody),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.close),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(l10n.adminApprove),
        ),
      ],
    );
  },
);
