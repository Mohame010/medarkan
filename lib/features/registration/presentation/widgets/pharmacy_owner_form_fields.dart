import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/cubit/locale_cubit.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/utils/egyptian_phone_input_formatter.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacy_owner_registration_cubit.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacy_owner_registration_state.dart';
import 'package:medarkan/features/registration/presentation/widgets/registration_dropdown_field.dart';
import 'package:medarkan/features/registration/presentation/widgets/registration_validation_highlight.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PharmacyOwnerFormFields extends StatelessWidget {
  const PharmacyOwnerFormFields({
    required this.state,
    required this.cubit,
    required this.pharmacyNameController,
    required this.licenseHolderController,
    required this.managerNameController,
    required this.licenseNumberController,
    required this.addressController,
    required this.phoneController,
    required this.emailController,
    required this.emailFocusNode,
    required this.fieldKeys,
    required this.highlightedField,
    required this.resolveError,
    super.key,
  });

  final PharmacyOwnerRegistrationState state;
  final PharmacyOwnerRegistrationCubit cubit;
  final TextEditingController pharmacyNameController;
  final TextEditingController licenseHolderController;
  final TextEditingController managerNameController;
  final TextEditingController licenseNumberController;
  final TextEditingController addressController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final FocusNode emailFocusNode;
  final Map<String, GlobalKey> fieldKeys;
  final String? highlightedField;
  final String? Function(String?) resolveError;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final langCode = context.read<LocaleCubit>().state.locale.languageCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationValidationHighlight(
          key: fieldKeys['pharmacyName'],
          highlighted: highlightedField == 'pharmacyName',
          child: AppTextField(
            controller: pharmacyNameController,
            label: l10n.pharmacyNameLabel,
            hintText: 'مثال: صيدلية المسجد الأقصى',
            sublabel: l10n.pharmacyNameHint,
            prefixIcon: const Icon(Icons.storefront_outlined),
            isRequired: true,
            errorText: resolveError(state.pharmacyNameError),
            textInputAction: TextInputAction.next,
            onChanged: state.pharmacyNameError != null
                ? (v) => cubit.clearFieldErrorIfValid('pharmacyName', v)
                : null,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        RegistrationValidationHighlight(
          key: fieldKeys['licenseHolderName'],
          highlighted: highlightedField == 'licenseHolderName',
          child: AppTextField(
            controller: licenseHolderController,
            label: l10n.licenseHolderNameLabel,
            hintText: 'مثال: مصطفى عبدالقوي محمد محمود',
            sublabel: l10n.licenseHolderNameHint,
            prefixIcon: const Icon(Icons.person_outline),
            isRequired: true,
            errorText: resolveError(state.licenseHolderNameError),
            textInputAction: TextInputAction.next,
            onChanged: state.licenseHolderNameError != null
                ? (v) => cubit.clearFieldErrorIfValid('licenseHolderName', v)
                : null,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        RegistrationValidationHighlight(
          key: fieldKeys['managerName'],
          highlighted: highlightedField == 'managerName',
          child: AppTextField(
            controller: managerNameController,
            label: l10n.managerNameLabel,
            hintText: 'مثال: عبدالله محمد جمال الحسيني',
            sublabel: l10n.managerNameHint,
            prefixIcon: const Icon(Icons.badge_outlined),
            isRequired: false,
            errorText: resolveError(state.managerNameError),
            textInputAction: TextInputAction.next,
            onChanged: state.managerNameError != null
                ? (v) => cubit.clearFieldErrorIfValid('managerName', v)
                : null,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        RegistrationValidationHighlight(
          key: fieldKeys['licenseNumber'],
          highlighted: highlightedField == 'licenseNumber',
          child: AppTextField(
            controller: licenseNumberController,
            label: l10n.licenseNumberLabel,
            hintText: l10n.licenseNumberHint,
            prefixIcon: const Icon(Icons.pin_outlined),
            textDirection: TextDirection.ltr,
            keyboardType: TextInputType.visiblePassword,
            isRequired: true,
            errorText: resolveError(state.licenseNumberError),
            textInputAction: TextInputAction.next,
            onChanged: state.licenseNumberError != null
                ? (v) => cubit.clearFieldErrorIfValid('licenseNumber', v)
                : null,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        RegistrationValidationHighlight(
          key: fieldKeys['governorate'],
          highlighted: highlightedField == 'governorate',
          child: RegistrationDropdownField<Governorate>(
            label: l10n.governorateLabel,
            hintText: l10n.selectGovernorate,
            value: state.selectedGovernorate,
            items: state.governorates,
            itemLabel: (g) => g.localizedName(langCode),
            onChanged: cubit.selectGovernorate,
            prefixIcon: const Icon(Icons.map_outlined),
            errorText: resolveError(state.governorateError),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        RegistrationValidationHighlight(
          key: fieldKeys['address'],
          highlighted: highlightedField == 'address',
          child: AppTextField(
            controller: addressController,
            label: l10n.detailedAddressLabel,
            hintText: l10n.detailedAddressHint,
            prefixIcon: const Icon(Icons.location_on_outlined),
            maxLines: 2,
            minLines: 1,
            isRequired: true,
            errorText: resolveError(state.addressError),
            textInputAction: TextInputAction.next,
            onChanged: state.addressError != null
                ? (v) => cubit.clearFieldErrorIfValid('address', v)
                : null,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        RegistrationValidationHighlight(
          key: fieldKeys['phone'],
          highlighted: highlightedField == 'phone',
          child: AppTextField(
            controller: phoneController,
            label: l10n.phoneLabel,
            hintText: l10n.phoneHint,
            prefixIcon: const Icon(Icons.phone_outlined),
            keyboardType: TextInputType.phone,
            inputFormatters: [EgyptianPhoneInputFormatter()],
            maxLength: 13,
            textDirection: TextDirection.ltr,
            isRequired: true,
            errorText: resolveError(state.phoneError),
            textInputAction: TextInputAction.next,
            onChanged: state.phoneError != null
                ? (v) => cubit.clearFieldErrorIfValid('phone', v)
                : null,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        RegistrationValidationHighlight(
          key: fieldKeys['email'],
          highlighted: highlightedField == 'email',
          child: AppTextField(
            controller: emailController,
            focusNode: emailFocusNode,
            label: l10n.emailOptionalLabel,
            hintText: l10n.emailOptionalHint,
            prefixIcon: const Icon(Icons.email_outlined),
            keyboardType: TextInputType.emailAddress,
            textDirection: TextDirection.ltr,
            textInputAction: TextInputAction.done,
          ),
        ),
      ],
    );
  }
}
