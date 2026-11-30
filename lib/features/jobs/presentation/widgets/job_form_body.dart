import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_form_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_form_state.dart';
import 'package:medarkan/features/jobs/presentation/utils/job_l10n.dart';
import 'package:medarkan/features/jobs/presentation/widgets/job_form.dart';

class JobFormBottomBar extends StatelessWidget {
  const JobFormBottomBar({
    required this.state,
    required this.pharmacyId,
    required this.eligible,
    required this.onSubmit,
    super.key,
  });

  final JobFormState state;
  final String? pharmacyId;
  final bool eligible;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppButton(
          text: state.isEditing
              ? context.l10n.jobSaveAction
              : context.l10n.jobCreateAction,
          isLoading: state.status == JobFormStatus.submitting,
          onPressed: pharmacyId != null && eligible ? onSubmit : null,
        ),
        if (pharmacyId == null || !eligible) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.l10n.jobPharmacyHint,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class JobFormBody extends StatelessWidget {
  const JobFormBody({
    required this.state,
    required this.controllers,
    required this.focusNodes,
    required this.errors,
    required this.selectedPharmacyId,
    required this.targetRole,
    required this.employmentType,
    required this.salaryPeriod,
    required this.housingProvided,
    required this.transportAllowance,
    required this.durationDays,
    required this.centerCode,
    required this.areaCode,
    required this.customCenterController,
    required this.customAreaController,
    required this.customCenterFocusNode,
    required this.customAreaFocusNode,
    required this.questions,
    required this.onPharmacyChanged,
    required this.onTargetRoleChanged,
    required this.onEmploymentTypeChanged,
    required this.onFieldChanged,
    required this.onSalaryPeriodChanged,
    required this.onHousingChanged,
    required this.onTransportChanged,
    required this.onDurationChanged,
    required this.onCenterChanged,
    required this.onAreaChanged,
    required this.onQuestionToggled,
    required this.onCustomQuestionAdded,
    required this.onQuestionRemoved,
    super.key,
  });

  final JobFormState state;
  final Map<String, TextEditingController> controllers;
  final Map<String, FocusNode> focusNodes;
  final Map<String, String> errors;
  final String? selectedPharmacyId;
  final String targetRole;
  final String employmentType;
  final String? salaryPeriod;
  final bool housingProvided;
  final bool transportAllowance;
  final int durationDays;
  final String? centerCode;
  final String? areaCode;
  final TextEditingController customCenterController;
  final TextEditingController customAreaController;
  final FocusNode customCenterFocusNode;
  final FocusNode customAreaFocusNode;
  final List<JobQuestion> questions;
  final ValueChanged<String?> onPharmacyChanged;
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

  @override
  Widget build(BuildContext context) {
    final loading =
        state.status == JobFormStatus.initial ||
        state.status == JobFormStatus.loading;
    if (loading) return const AppLoadingSkeleton(rows: 6);
    if (state.status == JobFormStatus.failure && state.job == null) {
      return AppStateView(
        icon: Icons.error_outline,
        title: jobErrorMessage(context.l10n, state.errorCode),
        body: jobErrorMessage(context.l10n, state.errorCode),
        actionLabel: context.l10n.retryButton,
        onAction: context.read<JobFormCubit>().load,
      );
    }
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: JobForm(
        controllers: controllers,
        focusNodes: focusNodes,
        errors: errors,
        pharmacies: state.pharmacies,
        selectedPharmacyId: selectedPharmacyId,
        targetRole: targetRole,
        employmentType: employmentType,
        salaryPeriod: salaryPeriod,
        housingProvided: housingProvided,
        transportAllowance: transportAllowance,
        durationDays: durationDays,
        centerCode: centerCode,
        areaCode: areaCode,
        centers: state.centers,
        customCenterController: customCenterController,
        customAreaController: customAreaController,
        customCenterFocusNode: customCenterFocusNode,
        customAreaFocusNode: customAreaFocusNode,
        questions: questions,
        isEditing: state.isEditing,
        onPharmacyChanged: onPharmacyChanged,
        onTargetRoleChanged: onTargetRoleChanged,
        onEmploymentTypeChanged: onEmploymentTypeChanged,
        onFieldChanged: onFieldChanged,
        onSalaryPeriodChanged: onSalaryPeriodChanged,
        onHousingChanged: onHousingChanged,
        onTransportChanged: onTransportChanged,
        onDurationChanged: onDurationChanged,
        onCenterChanged: onCenterChanged,
        onAreaChanged: onAreaChanged,
        onQuestionToggled: onQuestionToggled,
        onCustomQuestionAdded: onCustomQuestionAdded,
        onQuestionRemoved: onQuestionRemoved,
        onPharmaciesChanged: context.read<JobFormCubit>().load,
      ),
    );
  }
}
