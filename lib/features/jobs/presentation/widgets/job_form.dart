import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/location/egypt_admin_location.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/jobs/presentation/widgets/job_form_compensation_section.dart';
import 'package:medarkan/features/jobs/presentation/widgets/job_form_details_section.dart';
import 'package:medarkan/features/jobs/presentation/widgets/job_location_questions_section.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';
import 'package:medarkan/features/jobs/presentation/widgets/job_pharmacy_option.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';

void _ignoreFieldChange(String _) {}
void _ignoreNullableFieldChange(String? _) {}
void _ignoreQuestionChange(JobQuestion _) {}
void _ignoreQuestionText(String _) {}

class JobForm extends StatelessWidget {
  const JobForm({
    required this.controllers,
    required this.focusNodes,
    required this.errors,
    required this.pharmacies,
    required this.selectedPharmacyId,
    required this.targetRole,
    required this.employmentType,
    required this.salaryPeriod,
    required this.housingProvided,
    required this.transportAllowance,
    required this.durationDays,
    this.centerCode,
    this.areaCode,
    this.centers = const [],
    required this.customCenterController,
    required this.customAreaController,
    required this.customCenterFocusNode,
    required this.customAreaFocusNode,
    this.questions = const [],
    required this.isEditing,
    required this.onPharmacyChanged,
    required this.onTargetRoleChanged,
    required this.onEmploymentTypeChanged,
    this.onFieldChanged = _ignoreFieldChange,
    required this.onSalaryPeriodChanged,
    required this.onHousingChanged,
    required this.onTransportChanged,
    required this.onDurationChanged,
    this.onCenterChanged = _ignoreNullableFieldChange,
    this.onAreaChanged = _ignoreNullableFieldChange,
    this.onQuestionToggled = _ignoreQuestionChange,
    this.onCustomQuestionAdded = _ignoreQuestionText,
    this.onQuestionRemoved = _ignoreQuestionText,
    required this.onPharmaciesChanged,
    super.key,
  });

  final Map<String, TextEditingController> controllers;
  final Map<String, FocusNode> focusNodes;
  final Map<String, String> errors;
  final List<Pharmacy> pharmacies;
  final String? selectedPharmacyId;
  final String targetRole;
  final String employmentType;
  final String? salaryPeriod;
  final bool housingProvided;
  final bool transportAllowance;
  final int durationDays;
  final String? centerCode;
  final String? areaCode;
  final List<EgyptCenter> centers;
  final TextEditingController customCenterController;
  final TextEditingController customAreaController;
  final FocusNode customCenterFocusNode;
  final FocusNode customAreaFocusNode;
  final List<JobQuestion> questions;
  final bool isEditing;
  final ValueChanged<String> onPharmacyChanged;
  final ValueChanged<String> onTargetRoleChanged;
  final ValueChanged<String> onEmploymentTypeChanged;
  final ValueChanged<String> onFieldChanged;
  final ValueChanged<String?> onSalaryPeriodChanged;
  final ValueChanged<bool> onHousingChanged;
  final ValueChanged<bool> onTransportChanged;
  final ValueChanged<int> onDurationChanged;
  final ValueChanged<String?> onCenterChanged;
  final ValueChanged<String?> onAreaChanged;
  final ValueChanged<JobQuestion> onQuestionToggled;
  final ValueChanged<String> onCustomQuestionAdded;
  final ValueChanged<String> onQuestionRemoved;
  final Future<void> Function() onPharmaciesChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.jobPharmacyLabel,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final pharmacy in pharmacies)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
            child: JobPharmacyOption(
              pharmacy: pharmacy,
              selected: pharmacy.id == selectedPharmacyId,
              locked: isEditing,
              onSelected: onPharmacyChanged,
              onEligibilityChanged: onPharmaciesChanged,
            ),
          ),
        if (pharmacies.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              l10n.jobErrorPharmacyNotFound,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        const SizedBox(height: AppSpacing.xxl),
        JobFormDetailsSection(
          controllers: controllers,
          focusNodes: focusNodes,
          errors: errors,
          targetRole: targetRole,
          employmentType: employmentType,
          onTargetRoleChanged: onTargetRoleChanged,
          onEmploymentTypeChanged: onEmploymentTypeChanged,
          onFieldChanged: onFieldChanged,
          showLegacyArea: !controllers.containsKey('street'),
        ),
        if (controllers['street'] case final streetController?) ...[
          const SizedBox(height: AppSpacing.xxl),
          JobLocationQuestionsSection(
            governorateId: pharmacies
                .where((item) => item.id == selectedPharmacyId)
                .firstOrNull
                ?.governorateId,
            centerCode: centerCode,
            areaCode: areaCode,
            centers: centers,
            customCenterController: customCenterController,
            customAreaController: customAreaController,
            customCenterFocusNode: customCenterFocusNode,
            customAreaFocusNode: customAreaFocusNode,
            customCenterError: errors['customCenter'] == null
                ? null
                : l10n.jobErrorLocationDetails,
            customAreaError: errors['customArea'] == null
                ? null
                : l10n.jobErrorLocationDetails,
            streetController: streetController,
            streetFocusNode: focusNodes['street']!,
            streetError: errors['street'] == null
                ? null
                : l10n.jobErrorLocationDetails,
            questions: questions,
            onCenterChanged: onCenterChanged,
            onAreaChanged: onAreaChanged,
            onQuestionToggled: onQuestionToggled,
            onCustomQuestionAdded: onCustomQuestionAdded,
            onQuestionRemoved: onQuestionRemoved,
          ),
        ],
        const SizedBox(height: AppSpacing.xxl),
        JobFormCompensationSection(
          controllers: controllers,
          focusNodes: focusNodes,
          errors: errors,
          salaryPeriod: salaryPeriod,
          housingProvided: housingProvided,
          transportAllowance: transportAllowance,
          onSalaryPeriodChanged: onSalaryPeriodChanged,
          onHousingChanged: onHousingChanged,
          onTransportChanged: onTransportChanged,
          onFieldChanged: onFieldChanged,
        ),
        if (!isEditing) ...[
          const SizedBox(height: AppSpacing.xxl),
          Text(
            l10n.jobDurationLabel,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SegmentedButton<int>(
            segments: [7, 14, 30]
                .map(
                  (days) => ButtonSegment(
                    value: days,
                    label: Text(l10n.jobDurationDays(days)),
                  ),
                )
                .toList(growable: false),
            selected: {durationDays},
            onSelectionChanged: (value) => onDurationChanged(value.single),
          ),
        ],
        const SizedBox(height: AppSpacing.huge),
      ],
    );
  }
}
