import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/features/jobs/domain/entities/job_validation.dart';

class JobFormCompensationSection extends StatelessWidget {
  const JobFormCompensationSection({
    required this.controllers,
    required this.focusNodes,
    required this.errors,
    required this.salaryPeriod,
    required this.housingProvided,
    required this.transportAllowance,
    required this.onSalaryPeriodChanged,
    required this.onHousingChanged,
    required this.onTransportChanged,
    required this.onFieldChanged,
    super.key,
  });

  final Map<String, TextEditingController> controllers;
  final Map<String, FocusNode> focusNodes;
  final Map<String, String> errors;
  final String? salaryPeriod;
  final bool housingProvided;
  final bool transportAllowance;
  final ValueChanged<String?> onSalaryPeriodChanged;
  final ValueChanged<bool> onHousingChanged;
  final ValueChanged<bool> onTransportChanged;
  final ValueChanged<String> onFieldChanged;

  static final _digitsOnlyFormatter = FilteringTextInputFormatter.allow(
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
          l10n.jobSalarySectionTitle,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        DropdownButtonFormField<String?>(
          initialValue: salaryPeriod,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.jobSalaryPeriodLabel,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
          ),
          items: [
            DropdownMenuItem(
              value: null,
              child: Text(l10n.jobSalaryPeriodNone),
            ),
            DropdownMenuItem(value: 'month', child: Text(l10n.jobSalaryMonth)),
            DropdownMenuItem(value: 'shift', child: Text(l10n.jobSalaryShift)),
          ],
          onChanged: onSalaryPeriodChanged,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          controller: controllers['salaryMin'],
          focusNode: focusNodes['salaryMin'],
          label: l10n.jobSalaryAmountLabel,
          hintText: l10n.jobSalaryAmountHint,
          maxLength: JobValidation.salaryMaxLength,
          errorText: _error(context, 'salary'),
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          inputFormatters: [
            _digitsOnlyFormatter,
            LengthLimitingTextInputFormatter(JobValidation.salaryMaxLength),
          ],
          textInputAction: TextInputAction.next,
          onChanged: (_) => onFieldChanged('salaryMin'),
        ),
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (context, constraints) {
            final optionWidth = (constraints.maxWidth - AppSpacing.sm) / 2;
            return Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                SizedBox(
                  width: optionWidth,
                  child: _BenefitOption(
                    icon: Icons.home_outlined,
                    label: l10n.jobHousingLabel,
                    selected: housingProvided,
                    onTap: () => onHousingChanged(!housingProvided),
                  ),
                ),
                SizedBox(
                  width: optionWidth,
                  child: _BenefitOption(
                    icon: Icons.directions_bus_outlined,
                    label: l10n.jobTransportLabel,
                    selected: transportAllowance,
                    onTap: () => onTransportChanged(!transportAllowance),
                  ),
                ),
              ],
            );
          },
        ),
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

class _BenefitOption extends StatelessWidget {
  const _BenefitOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      checked: selected,
      label: label,
      child: Material(
        color: selected ? colors.primaryContainer : colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          side: BorderSide(
            color: selected ? colors.primary : colors.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: selected ? colors.primary : colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: selected ? colors.onPrimaryContainer : null,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      key: ValueKey(selected),
                      size: 20,
                      color: selected ? colors.primary : colors.outline,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
