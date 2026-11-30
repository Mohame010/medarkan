import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/utils/egyptian_phone_input_formatter.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/features/lookups/domain/entities/bar_branch.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/registration/presentation/cubit/legal_consultant_registration_cubit.dart';
import 'package:medarkan/features/registration/presentation/cubit/legal_consultant_registration_state.dart';
import 'package:medarkan/features/registration/presentation/widgets/registration_dropdown_field.dart';
import 'package:medarkan/features/registration/presentation/widgets/registration_validation_highlight.dart';

class LegalConsultantFormFields extends StatelessWidget {
  const LegalConsultantFormFields({
    required this.state,
    required this.cubit,
    required this.nameController,
    required this.phoneController,
    required this.emailController,
    required this.emailFocusNode,
    required this.barNumberController,
    required this.bioController,
    required this.rateController,
    required this.fieldKeys,
    required this.highlightedField,
    required this.resolveError,
    required this.gradeLabel,
    super.key,
  });

  final LegalConsultantRegistrationState state;
  final LegalConsultantRegistrationCubit cubit;
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final FocusNode emailFocusNode;
  final TextEditingController barNumberController;
  final TextEditingController bioController;
  final TextEditingController rateController;
  final Map<String, GlobalKey> fieldKeys;
  final String? highlightedField;
  final String? Function(String?) resolveError;
  final String Function(String) gradeLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final years = List.generate(
      DateTime.now().year - 1959,
      (index) => DateTime.now().year - index,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationValidationHighlight(
          key: fieldKeys['name'],
          highlighted: highlightedField == 'name',
          child: AppTextField(
            controller: nameController,
            label: l10n.legalFullNameLabel,
            sublabel: l10n.legalFullNameHint,
            isRequired: true,
            errorText: resolveError(state.fieldErrors['name']),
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
            keyboardType: TextInputType.phone,
            inputFormatters: [EgyptianPhoneInputFormatter()],
            maxLength: 13,
            textDirection: TextDirection.ltr,
            isRequired: true,
            errorText: resolveError(state.fieldErrors['phone']),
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
            keyboardType: TextInputType.emailAddress,
            textDirection: TextDirection.ltr,
            prefixIcon: const Icon(Icons.email_outlined),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        RegistrationValidationHighlight(
          key: fieldKeys['governorate'],
          highlighted: highlightedField == 'governorate',
          child: RegistrationDropdownField<Governorate>(
            label: l10n.governorateLabel,
            value: state.selectedGovernorate,
            items: state.governorates,
            itemLabel: (item) => item.localizedName(locale),
            onChanged: cubit.selectGovernorate,
            prefixIcon: const Icon(Icons.map_outlined),
            errorText: resolveError(state.fieldErrors['governorate']),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        RegistrationValidationHighlight(
          key: fieldKeys['barNumber'],
          highlighted: highlightedField == 'barNumber',
          child: AppTextField(
            controller: barNumberController,
            label: l10n.legalBarNumberLabel,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
            isRequired: true,
            errorText: resolveError(state.fieldErrors['barNumber']),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        RegistrationValidationHighlight(
          key: fieldKeys['branch'],
          highlighted: highlightedField == 'branch',
          child: RegistrationDropdownField<BarBranch>(
            label: l10n.legalBarBranchLabel,
            value: state.selectedBarBranch,
            items: state.barBranches,
            itemLabel: (item) => item.localizedName(locale),
            onChanged: cubit.selectBarBranch,
            prefixIcon: const Icon(Icons.account_balance_outlined),
            errorText: resolveError(state.fieldErrors['branch']),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        RegistrationValidationHighlight(
          key: fieldKeys['grade'],
          highlighted: highlightedField == 'grade',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.legalBarGradeLabel,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: LegalConsultantRegistrationCubit.grades
                    .map(
                      (grade) => ChoiceChip(
                        label: Text(gradeLabel(grade)),
                        selected: state.selectedGrade == grade,
                        onSelected: (_) => cubit.selectGrade(grade),
                      ),
                    )
                    .toList(growable: false),
              ),
              if (state.fieldErrors['grade'] != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  resolveError(state.fieldErrors['grade'])!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        RegistrationValidationHighlight(
          key: fieldKeys['year'],
          highlighted: highlightedField == 'year',
          child: RegistrationDropdownField<int>(
            label: l10n.legalFirstRegistrationYearLabel,
            value: state.selectedYear,
            items: years,
            itemLabel: (item) => item.toString(),
            onChanged: cubit.selectYear,
            prefixIcon: const Icon(Icons.calendar_today_outlined),
            errorText: resolveError(state.fieldErrors['year']),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        RegistrationValidationHighlight(
          key: fieldKeys['specialties'],
          highlighted: highlightedField == 'specialties',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.legalSpecialtiesLabel,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                l10n.legalSpecialtiesHint,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: state.specialties
                    .map(
                      (specialty) => FilterChip(
                        label: Text(specialty.localizedName(locale)),
                        selected: state.selectedSpecialtyCodes.contains(
                          specialty.code,
                        ),
                        onSelected: (_) =>
                            cubit.toggleSpecialty(specialty.code),
                      ),
                    )
                    .toList(growable: false),
              ),
              if (state.fieldErrors['specialties'] != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  resolveError(state.fieldErrors['specialties'])!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        RegistrationValidationHighlight(
          key: fieldKeys['bio'],
          highlighted: highlightedField == 'bio',
          child: AppTextField(
            controller: bioController,
            label: l10n.legalBioLabel,
            hintText: l10n.legalBioHint,
            helperText: '${bioController.text.characters.length}/1000',
            maxLines: 6,
            minLines: 3,
            inputFormatters: [LengthLimitingTextInputFormatter(1000)],
            errorText: resolveError(state.fieldErrors['bio']),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        RegistrationValidationHighlight(
          key: fieldKeys['rate'],
          highlighted: highlightedField == 'rate',
          child: AppTextField(
            controller: rateController,
            label: l10n.legalHourlyRateLabel,
            sublabel: l10n.legalHourlyRateHint,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            isRequired: true,
            errorText: resolveError(state.fieldErrors['rate']),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        RegistrationValidationHighlight(
          key: fieldKeys['consent'],
          highlighted: highlightedField == 'consent',
          child: AppSectionCard(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: state.consent,
              onChanged: (value) => cubit.setConsent(value ?? false),
              title: Text(l10n.legalConsentPlaceholder),
              subtitle: state.fieldErrors['consent'] == null
                  ? null
                  : Text(
                      resolveError(state.fieldErrors['consent'])!,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ),
        ),
      ],
    );
  }
}
