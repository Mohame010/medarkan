import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_claim.dart';
import 'package:medarkan/features/lookups/domain/entities/syndicate_branch.dart';
import 'package:medarkan/features/lookups/domain/entities/bar_branch.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/presentation/utils/verification_l10n_extensions.dart';

class AdminRequestDetailsCard extends StatelessWidget {
  const AdminRequestDetailsCard({required this.claim, this.branch, super.key});

  final AdminClaim claim;
  final Object? branch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final document = VerificationDocumentType.fromCode(claim.documentType);
    final date = claim.claimedExpiryDate == null
        ? l10n.adminValueUnavailable
        : DateFormat.yMMMd(locale).format(claim.claimedExpiryDate!.toLocal());
    final rows = <(String, String)>[
      (l10n.adminLabelName, claim.submittedFullName),
      (
        l10n.adminLabelKind,
        claim.kind == 'legal_consultant'
            ? l10n.adminKindLegalConsultant
            : claim.kind == 'pharmacist'
            ? l10n.adminKindPharmacist
            : l10n.adminKindIntern,
      ),
      (
        l10n.adminLabelDocument,
        document?.label(l10n) ?? l10n.adminValueUnavailable,
      ),
      (
        l10n.adminLabelRegistration,
        claim.registrationNumber ?? l10n.adminValueUnavailable,
      ),
      (
        l10n.adminLabelBranch,
        switch (branch) {
          SyndicateBranch value => value.localizedName(locale),
          BarBranch value => value.localizedName(locale),
          _ => l10n.adminValueUnavailable,
        },
      ),
      (l10n.adminLabelExpiry, date),
      if (claim.kind == 'legal_consultant')
        (
          l10n.adminConsultantGrade,
          switch (claim.barGrade) {
            'under_training' => l10n.legalGradeUnderTraining,
            'primary_courts' => l10n.legalGradePrimary,
            'appeal_courts' => l10n.legalGradeAppeal,
            'cassation_courts' => l10n.legalGradeCassation,
            _ => l10n.adminValueUnavailable,
          },
        ),
      if (claim.kind == 'legal_consultant')
        (
          l10n.adminConsultantFirstYear,
          claim.barFirstRegistrationYear?.toString() ??
              l10n.adminValueUnavailable,
        ),
    ];

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.adminRequestDetails,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            for (var index = 0; index < rows.length; index++) ...[
              _LabelValueRow(label: rows[index].$1, value: rows[index].$2),
              if (index < rows.length - 1)
                const Divider(height: AppSpacing.xxl),
            ],
          ],
        ),
      ),
    );
  }
}

class _LabelValueRow extends StatelessWidget {
  const _LabelValueRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(label, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: AppSpacing.xs),
      SelectableText(
        value,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    ],
  );
}
