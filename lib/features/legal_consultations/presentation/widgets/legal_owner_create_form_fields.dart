import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/features/lookups/domain/entities/legal_specialty.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';

class LegalOwnerCreateFormFields extends StatelessWidget {
  const LegalOwnerCreateFormFields({
    required this.verifiedPharmacies,
    required this.specialties,
    required this.allowNoPharmacy,
    required this.pharmacyId,
    required this.category,
    required this.urgency,
    required this.titleController,
    required this.descriptionController,
    required this.phoneController,
    required this.validateTitle,
    required this.validateDescription,
    required this.validatePhone,
    required this.onPharmacyChanged,
    required this.onCategoryChanged,
    required this.onUrgencyChanged,
    required this.onTextChanged,
    super.key,
  });

  final List<Pharmacy> verifiedPharmacies;
  final List<LegalSpecialty> specialties;
  final bool allowNoPharmacy;
  final String? pharmacyId;
  final String category;
  final String urgency;
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final TextEditingController phoneController;
  final FormFieldValidator<String> validateTitle;
  final FormFieldValidator<String> validateDescription;
  final FormFieldValidator<String> validatePhone;
  final ValueChanged<String?> onPharmacyChanged;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<String> onUrgencyChanged;
  final VoidCallback onTextChanged;

  static final _safeTextFormatter = FilteringTextInputFormatter.allow(
    RegExp(r"[\p{L}\p{M}\p{N}\s.,،:؛;!?؟()\-_/']", unicode: true),
  );
  static final _phoneFormatter = FilteringTextInputFormatter.allow(
    RegExp(r'[0-9٠-٩]'),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (verifiedPharmacies.isEmpty && !allowNoPharmacy)
          AppSectionCard(
            padding: EdgeInsetsDirectional.zero,
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l10n.legalOwnerVerifyPharmacy),
              subtitle: Text(l10n.legalOwnerVerifyPharmacyBody),
            ),
          )
        else if (verifiedPharmacies.isNotEmpty)
          DropdownButtonFormField<String>(
            initialValue: pharmacyId,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.jobPharmacyLabel,
              helperText: l10n.legalOwnerSelectPharmacy,
            ),
            items: verifiedPharmacies
                .map((p) => DropdownMenuItem(value: p.id, child: Text(p.name)))
                .toList(growable: false),
            validator: (v) =>
                allowNoPharmacy || verifiedPharmacies.any((p) => p.id == v)
                    ? null
                    : l10n.validationRequiredField,
            onChanged: onPharmacyChanged,
          ),
        if (verifiedPharmacies.isNotEmpty || !allowNoPharmacy)
          const SizedBox(height: AppSpacing.lg),
        DropdownButtonFormField<String>(
          initialValue: category,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.legalCategoryFilter,
            helperText: l10n.legalOwnerCategoryHelper,
          ),
          items: specialties
              .map(
                (s) => DropdownMenuItem(
                  value: s.code,
                  child: Text(
                    s.localizedName(Localizations.localeOf(context).languageCode),
                  ),
                ),
              )
              .toList(growable: false),
          onChanged: (v) => onCategoryChanged(v ?? 'other'),
        ),
        const SizedBox(height: AppSpacing.lg),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'normal', label: Text(l10n.legalNormal)),
            ButtonSegment(value: 'urgent', label: Text(l10n.legalUrgent)),
          ],
          selected: {urgency},
          onSelectionChanged: (v) => onUrgencyChanged(v.first),
        ),
        if (urgency == 'urgent') ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.legalOwnerUrgentExplanation,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        TextFormField(
          controller: titleController,
          maxLength: 100,
          textInputAction: TextInputAction.next,
          inputFormatters: [_safeTextFormatter],
          onChanged: (_) => onTextChanged(),
          validator: validateTitle,
          decoration: InputDecoration(
            labelText: l10n.legalOwnerTitle,
            hintText: l10n.legalOwnerTitleHint,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: descriptionController,
          maxLength: 2000,
          minLines: 5,
          maxLines: 8,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          inputFormatters: [_safeTextFormatter],
          onChanged: (_) => onTextChanged(),
          validator: validateDescription,
          decoration: InputDecoration(
            labelText: l10n.legalOwnerDescription,
            hintText: l10n.legalOwnerDescriptionHint,
            helperText: l10n.legalOwnerPrivacyWarning,
            helperMaxLines: 3,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.done,
          maxLength: 11,
          inputFormatters: [_phoneFormatter],
          onChanged: (_) => onTextChanged(),
          validator: validatePhone,
          decoration: InputDecoration(
            labelText: l10n.legalOwnerContactPhoneOptional,
            hintText: l10n.legalOwnerContactPhoneHint,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}
