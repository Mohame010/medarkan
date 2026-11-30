import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/cubit/locale_cubit.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/utils/egyptian_phone_input_formatter.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacist_registration_cubit.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacist_registration_state.dart';
import 'package:medarkan/features/registration/presentation/widgets/registration_dropdown_field.dart';
import 'package:medarkan/features/registration/presentation/widgets/registration_validation_highlight.dart';
import 'package:medarkan/features/registration/presentation/widgets/university_search_field.dart';

class PharmacistFormFields extends StatelessWidget {
  const PharmacistFormFields({
    required this.state,
    required this.cubit,
    required this.nameController,
    required this.phoneController,
    required this.emailController,
    required this.emailFocusNode,
    required this.fieldKeys,
    required this.highlightedField,
    required this.resolveError,
    super.key,
  });

  final PharmacistRegistrationState state;
  final PharmacistRegistrationCubit cubit;
  final TextEditingController nameController;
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
    final currentYear = DateTime.now().year;
    final years = List.generate(currentYear - 1960 + 1, (i) => currentYear - i);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationValidationHighlight(
          key: fieldKeys['name'],
          highlighted: highlightedField == 'name',
          child: AppTextField(
            controller: nameController,
            label: l10n.fullNameLabel,
            hintText: 'مثال: عبدالله محمد جمال الحسيني',
            sublabel: l10n.fullNameHintPharmacist,
            prefixIcon: const Icon(Icons.person_outline),
            isRequired: true,
            errorText: resolveError(state.nameError),
            textInputAction: TextInputAction.next,
            onChanged: state.nameError != null
                ? (v) => cubit.clearFieldErrorIfValid('name', v)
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
            textInputAction: TextInputAction.next,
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
            textInputAction: TextInputAction.done,
            onChanged: state.phoneError != null
                ? (v) => cubit.clearFieldErrorIfValid('phone', v)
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
          key: fieldKeys['university'],
          highlighted: highlightedField == 'university',
          child: UniversitySearchField(
            value: state.selectedUniversity,
            universities: state.universities,
            errorText: resolveError(state.universityError),
            onChanged: cubit.selectUniversity,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        RegistrationValidationHighlight(
          key: fieldKeys['year'],
          highlighted: highlightedField == 'year',
          child: RegistrationDropdownField<int>(
            label: l10n.graduationYearLabel,
            hintText: l10n.graduationYearHint,
            value: state.selectedGraduationYear,
            items: years,
            itemLabel: (y) => y.toString(),
            onChanged: cubit.selectGraduationYear,
            prefixIcon: const Icon(Icons.calendar_today_outlined),
            errorText: resolveError(state.yearError),
          ),
        ),
      ],
    );
  }
}
