import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/features/jobs/domain/entities/job_validation.dart';

class JobFormDetailsSection extends StatelessWidget {
  const JobFormDetailsSection({
    required this.controllers,
    required this.focusNodes,
    required this.errors,
    required this.targetRole,
    required this.employmentType,
    required this.onTargetRoleChanged,
    required this.onEmploymentTypeChanged,
    required this.onFieldChanged,
    this.showLegacyArea = true,
    super.key,
  });

  final Map<String, TextEditingController> controllers;
  final Map<String, FocusNode> focusNodes;
  final Map<String, String> errors;
  final String targetRole;
  final String employmentType;
  final ValueChanged<String> onTargetRoleChanged;
  final ValueChanged<String> onEmploymentTypeChanged;
  final ValueChanged<String> onFieldChanged;
  final bool showLegacyArea;

  static final _textOnlyFormatter = FilteringTextInputFormatter.deny(
    RegExp(r'[0-9٠-٩۰-۹]'),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.jobCreateTitle,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        DropdownButtonFormField<String>(
          initialValue: targetRole,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.jobTargetRoleLabel,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
          ),
          items: [
            DropdownMenuItem(
              value: 'pharmacist',
              child: Text(l10n.jobRolePharmacist),
            ),
            DropdownMenuItem(value: 'intern', child: Text(l10n.jobRoleIntern)),
            DropdownMenuItem(value: 'both', child: Text(l10n.jobRoleBoth)),
          ],
          onChanged: (value) => onTargetRoleChanged(value!),
        ),
        const SizedBox(height: AppSpacing.lg),
        DropdownButtonFormField<String>(
          initialValue: employmentType,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.jobEmploymentTypeLabel,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
          ),
          items: [
            DropdownMenuItem(
              value: 'full_time',
              child: Text(l10n.jobEmploymentFullTime),
            ),
            DropdownMenuItem(
              value: 'part_time',
              child: Text(l10n.jobEmploymentPartTime),
            ),
            DropdownMenuItem(
              value: 'shift',
              child: Text(l10n.jobEmploymentShift),
            ),
          ],
          onChanged: (value) => onEmploymentTypeChanged(value!),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          controller: controllers['title'],
          focusNode: focusNodes['title'],
          label: l10n.jobTitleLabel,
          hintText: l10n.jobTitleHint,
          maxLength: JobValidation.titleMaxLength,
          isRequired: true,
          errorText: _error(context, 'title'),
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => onFieldChanged('title'),
          inputFormatters: [
            _textOnlyFormatter,
            LengthLimitingTextInputFormatter(JobValidation.titleMaxLength),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          controller: controllers['description'],
          focusNode: focusNodes['description'],
          label: l10n.jobDescriptionLabel,
          hintText: l10n.jobDescriptionHint,
          helperText: l10n.jobDescriptionHelper,
          maxLength: JobValidation.descriptionMaxLength,
          errorText: _error(context, 'description'),
          minLines: 4,
          maxLines: 7,
          textInputAction: TextInputAction.newline,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => onFieldChanged('description'),
          inputFormatters: [
            const _DescriptionInputFormatter(),
            LengthLimitingTextInputFormatter(
              JobValidation.descriptionMaxLength,
            ),
          ],
        ),
        if (showLegacyArea) ...[
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            controller: controllers['area'],
            focusNode: focusNodes['area'],
            label: l10n.jobPublicAreaLabel,
            hintText: l10n.jobPublicAreaHint,
            maxLength: JobValidation.areaMaxLength,
            helperText: l10n.jobPublicAreaHelper,
            errorText: _error(context, 'area'),
            textInputAction: TextInputAction.next,
            onChanged: (_) => onFieldChanged('area'),
            inputFormatters: [
              _textOnlyFormatter,
              LengthLimitingTextInputFormatter(JobValidation.areaMaxLength),
            ],
          ),
        ],
      ],
    );
  }

  String? _error(BuildContext context, String field) {
    final code = errors[field];
    if (code == null) return null;
    return switch (code) {
      'invalid_title' => context.l10n.jobErrorTitle,
      'invalid_description' => context.l10n.jobErrorDescription,
      'invalid_area' => context.l10n.jobErrorArea,
      'contact_info_not_allowed' => context.l10n.jobErrorContact,
      _ => context.l10n.jobErrorSalary,
    };
  }
}

class _DescriptionInputFormatter extends TextInputFormatter {
  const _DescriptionInputFormatter();

  static final _fourConsecutiveDigits = RegExp(r'[0-9]{4,}');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalized = newValue.text.replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (
      match,
    ) {
      const arabic = '٠١٢٣٤٥٦٧٨٩';
      const eastern = '۰۱۲۳۴۵۶۷۸۹';
      final character = match.group(0)!;
      final arabicIndex = arabic.indexOf(character);
      return (arabicIndex >= 0 ? arabicIndex : eastern.indexOf(character))
          .toString();
    });
    return _fourConsecutiveDigits.hasMatch(normalized) ? oldValue : newValue;
  }
}
