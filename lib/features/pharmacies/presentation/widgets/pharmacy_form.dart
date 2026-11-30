import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';

class PharmacyForm extends StatelessWidget {
  const PharmacyForm({
    required this.nameController,
    required this.holderController,
    required this.managerController,
    required this.licenseController,
    required this.addressController,
    required this.focusNodes,
    required this.governorates,
    required this.selectedGovernorateId,
    required this.errors,
    required this.onGovernorateChanged,
    required this.onBlur,
    super.key,
  });

  final TextEditingController nameController;
  final TextEditingController holderController;
  final TextEditingController managerController;
  final TextEditingController licenseController;
  final TextEditingController addressController;
  final Map<String, FocusNode> focusNodes;
  final List<Governorate> governorates;
  final int? selectedGovernorateId;
  final Map<String, String> errors;
  final ValueChanged<int?> onGovernorateChanged;
  final void Function(String field, String value) onBlur;

  String? _message(BuildContext context, String field) {
    final code = errors[field];
    if (code == null) return null;
    final l10n = context.l10n;
    return switch (code) {
      'invalid_name' => l10n.pharmacyErrorName,
      'invalid_license' => l10n.pharmacyErrorLicense,
      'invalid_address' => l10n.pharmacyErrorAddress,
      _ => l10n.validationRequiredField,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: nameController,
          focusNode: focusNodes['name'],
          label: l10n.pharmacyNameLabel,
          hintText: l10n.pharmacyNameHint,
          errorText: _message(context, 'name'),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          controller: holderController,
          focusNode: focusNodes['licenseHolderName'],
          label: l10n.pharmacyLicenseHolderLabel,
          errorText: _message(context, 'licenseHolderName'),
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          controller: managerController,
          focusNode: focusNodes['managerName'],
          label: l10n.pharmacyManagerLabel,
          errorText: _message(context, 'managerName'),
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          onChanged: errors.containsKey('managerName')
              ? (v) => onBlur('managerName', v)
              : null,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          controller: licenseController,
          focusNode: focusNodes['licenseNumber'],
          label: l10n.pharmacyLicenseNumberLabel,
          errorText: _message(context, 'licenseNumber'),
          textInputAction: TextInputAction.next,
          textDirection: TextDirection.ltr,
          keyboardType: TextInputType.visiblePassword,
          inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
          onChanged: errors.containsKey('licenseNumber')
              ? (v) => onBlur('licenseNumber', v)
              : null,
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.pharmacyGovernorateLabel,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<int>(
          initialValue: selectedGovernorateId,
          isExpanded: true,
          decoration: InputDecoration(
            hintText: l10n.pharmacyGovernorateHint,
            errorText: _message(context, 'governorate'),
          ),
          items: governorates
              .map(
                (item) => DropdownMenuItem(
                  value: item.id,
                  child: Text(item.localizedName(language)),
                ),
              )
              .toList(growable: false),
          onChanged: onGovernorateChanged,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          controller: addressController,
          focusNode: focusNodes['address'],
          label: l10n.pharmacyAddressLabel,
          hintText: l10n.pharmacyAddressHint,
          errorText: _message(context, 'address'),
          minLines: 3,
          maxLines: 5,
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}
