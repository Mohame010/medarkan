import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/location/egypt_admin_location.dart';
import 'package:medarkan/core/location/egypt_location_fields.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';

class JobLocationQuestionsSection extends StatelessWidget {
  const JobLocationQuestionsSection({
    required this.governorateId,
    required this.centerCode,
    required this.areaCode,
    required this.centers,
    required this.customCenterController,
    required this.customAreaController,
    required this.customCenterFocusNode,
    required this.customAreaFocusNode,
    required this.streetController,
    required this.streetFocusNode,
    this.streetError,
    required this.questions,
    required this.onCenterChanged,
    required this.onAreaChanged,
    required this.onQuestionToggled,
    required this.onCustomQuestionAdded,
    required this.onQuestionRemoved,
    this.customCenterError,
    this.customAreaError,
    super.key,
  });

  final int? governorateId;
  final String? centerCode;
  final String? areaCode;
  final List<EgyptCenter> centers;
  final TextEditingController customCenterController;
  final TextEditingController customAreaController;
  final FocusNode customCenterFocusNode;
  final FocusNode customAreaFocusNode;
  final TextEditingController streetController;
  final FocusNode streetFocusNode;
  final String? streetError;
  final List<JobQuestion> questions;
  final ValueChanged<String?> onCenterChanged;
  final ValueChanged<String?> onAreaChanged;
  final ValueChanged<JobQuestion> onQuestionToggled;
  final ValueChanged<String> onCustomQuestionAdded;
  final ValueChanged<String> onQuestionRemoved;
  final String? customCenterError;
  final String? customAreaError;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final presets = [
      JobQuestion(
        id: 'scheduled_materials',
        text: l10n.jobQuestionScheduledMaterials,
      ),
      JobQuestion(
        id: 'work_under_pressure',
        text: l10n.jobQuestionWorkUnderPressure,
      ),
      JobQuestion(
        id: 'start_availability',
        text: l10n.jobQuestionStartAvailability,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.jobLocationSectionTitle,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.jobGovernorateFromPharmacy),
        const SizedBox(height: AppSpacing.md),
        EgyptLocationFields(
          governorateId: governorateId,
          centers: centers,
          centerCode: centerCode,
          areaCode: areaCode,
          customCenterController: customCenterController,
          customAreaController: customAreaController,
          customCenterFocusNode: customCenterFocusNode,
          customAreaFocusNode: customAreaFocusNode,
          customCenterError: customCenterError,
          customAreaError: customAreaError,
          onCenterChanged: onCenterChanged,
          onAreaChanged: onAreaChanged,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          controller: streetController,
          focusNode: streetFocusNode,
          label: l10n.jobStreetNeighborhoodLabel,
          hintText: l10n.jobStreetNeighborhoodHint,
          maxLength: 120,
          isRequired: true,
          errorText: streetError,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.xxl),
        Text(
          l10n.jobQuestionsSectionTitle,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.jobQuestionsHelper),
        const SizedBox(height: AppSpacing.md),
        for (final preset in presets)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: questions.any((item) => item.id == preset.id),
            title: Text(preset.text),
            onChanged: (_) => onQuestionToggled(preset),
          ),
        for (final question in questions.where(
          (item) => item.id.startsWith('custom_'),
        ))
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(question.text),
            trailing: IconButton(
              tooltip: l10n.jobQuestionRemoveAction,
              onPressed: () => onQuestionRemoved(question.id),
              icon: const Icon(Icons.delete_outline),
            ),
          ),
        OutlinedButton.icon(
          onPressed: questions.length >= 5
              ? null
              : () async {
                  final text = await showDialog<String>(
                    context: context,
                    builder: (_) => const _AddQuestionDialog(),
                  );
                  if (text != null) onCustomQuestionAdded(text);
                },
          icon: const Icon(Icons.add),
          label: Text(l10n.jobQuestionAddAction),
        ),
      ],
    );
  }
}

class _AddQuestionDialog extends StatefulWidget {
  const _AddQuestionDialog();
  @override
  State<_AddQuestionDialog> createState() => _AddQuestionDialogState();
}

class _AddQuestionDialogState extends State<_AddQuestionDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.jobQuestionAddTitle),
    content: AppTextField(
      controller: _controller,
      label: context.l10n.jobQuestionLabel,
      maxLength: 200,
      minLines: 2,
      maxLines: 4,
      textInputAction: TextInputAction.done,
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.jobCancelAction),
      ),
      FilledButton(
        onPressed: () {
          final value = _controller.text.trim();
          if (value.isNotEmpty) Navigator.pop(context, value);
        },
        child: Text(context.l10n.jobQuestionAddAction),
      ),
    ],
  );
}
