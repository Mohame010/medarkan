import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_claim.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_review_l10n.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';

class AdminPharmacyDetailsCard extends StatelessWidget {
  const AdminPharmacyDetailsCard({
    required this.claim,
    required this.governorate,
    this.collapsible = false,
    super.key,
  });

  final AdminPharmacyClaim claim;
  final Governorate? governorate;
  final bool collapsible;

  @override
  Widget build(BuildContext context) {
    final content = _DetailsRows(claim: claim, governorate: governorate);
    return Card(
      elevation: 0,
      child: collapsible
          ? ExpansionTile(
              initiallyExpanded: true,
              tilePadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xs,
              ),
              childrenPadding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              title: Text(context.l10n.adminPharmacySnapshotTitle),
              children: [content],
            )
          : Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.l10n.adminPharmacySnapshotTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  content,
                ],
              ),
            ),
    );
  }
}

class _DetailsRows extends StatelessWidget {
  const _DetailsRows({required this.claim, required this.governorate});
  final AdminPharmacyClaim claim;
  final Governorate? governorate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final rows = <(String, String)>[
      (l10n.adminPharmacyNameLabel, claim.pharmacyName),
      (l10n.adminPharmacyLicenseHolderLabel, claim.licenseHolderName),
      (l10n.adminPharmacyManagerLabel, claim.managerName),
      (l10n.adminPharmacyLicenseNumberLabel, claim.licenseNumber),
      (
        l10n.adminPharmacyGovernorateLabel,
        governorate?.localizedName(language) ?? l10n.adminValueUnavailable,
      ),
      (l10n.adminPharmacyAddressLabel, claim.address),
      (l10n.adminPharmacyApplicantNameLabel, claim.applicantFullName),
      (
        l10n.adminPharmacyApplicantRelationLabel,
        adminPharmacyRelationLabel(l10n, claim.applicantRelation),
      ),
      (
        l10n.adminPharmacyApplicantIdTypeLabel,
        adminPharmacyIdTypeLabel(l10n, claim.applicantIdType),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < rows.length; index++) ...[
          Text(rows[index].$1, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.xs),
          SelectableText(
            rows[index].$2,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (index < rows.length - 1) const Divider(height: AppSpacing.xxl),
        ],
      ],
    );
  }
}
