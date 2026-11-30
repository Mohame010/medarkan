import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';

class AdminReviewChecklist extends StatelessWidget {
  const AdminReviewChecklist({
    required this.values,
    required this.onChanged,
    this.descriptor = AdminReviewKindDescriptor.practitioner,
    super.key,
  });

  final List<bool> values;
  final void Function(int index, bool value) onChanged;
  final AdminReviewKindDescriptor descriptor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = descriptor.kind == AdminReviewKind.consultant
        ? [
            l10n.adminConsultantCheckName,
            l10n.adminConsultantCheckNumber,
            l10n.adminConsultantCheckPhotos,
            l10n.adminConsultantCheckCode,
            l10n.adminConsultantCheckProof,
          ]
        : descriptor.kind == AdminReviewKind.pharmacy
        ? [
            l10n.adminPharmacyCheckApplicantName,
            l10n.adminPharmacyCheckIdentity,
            l10n.adminPharmacyCheckLicense,
            l10n.adminPharmacyCheckRelation,
            l10n.adminPharmacyCheckFacade,
          ]
        : [
            l10n.adminCheckName,
            l10n.adminCheckNumber,
            l10n.adminCheckPhotos,
            l10n.adminCheckCode,
            l10n.adminCheckGenuine,
          ];
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xs,
              ),
              child: Text(
                l10n.adminChecklistTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (var index = 0; index < labels.length; index++)
              Semantics(
                checked: values[index],
                label: labels[index],
                child: CheckboxListTile(
                  value: values[index],
                  title: Text(labels[index]),
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (value) => onChanged(index, value ?? false),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
