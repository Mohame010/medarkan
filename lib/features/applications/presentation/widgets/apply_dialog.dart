import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';

class ApplySubmission {
  const ApplySubmission({required this.phone, required this.answers});
  final String phone;
  final List<JobQuestionAnswer> answers;
}

class ApplyDialog extends StatefulWidget {
  const ApplyDialog({required this.questions, super.key});
  final List<JobQuestion> questions;

  @override
  State<ApplyDialog> createState() => _ApplyDialogState();
}

class _ApplyDialogState extends State<ApplyDialog> {
  final _phoneController = TextEditingController();
  late final Map<String, TextEditingController> _answerControllers = {
    for (final question in widget.questions)
      question.id: TextEditingController(),
  };
  bool _consented = false;
  bool _showConsentError = false;
  bool _showAnswersError = false;

  @override
  void dispose() {
    _phoneController.dispose();
    for (final controller in _answerControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.applicationsApplyTitle),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _phoneController,
            label: context.l10n.applicationsPhoneLabel,
            helperText: context.l10n.applicationsPhoneHelper,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
          ),
          if (widget.questions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              context.l10n.applicationsQuestionsRequired,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.md),
            for (final question in widget.questions) ...[
              AppTextField(
                controller: _answerControllers[question.id],
                label: question.text,
                isRequired: true,
                minLines: 2,
                maxLines: 4,
                maxLength: 500,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            if (_showAnswersError)
              Text(
                context.l10n.applicationsAnswersRequired,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
          const SizedBox(height: AppSpacing.md),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _consented,
            title: Text(context.l10n.applicationsConsent),
            onChanged: (value) => setState(() {
              _consented = value ?? false;
              if (_consented) _showConsentError = false;
            }),
          ),
          if (_showConsentError)
            Text(
              context.l10n.applicationsConsentRequired,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.jobCancelAction),
      ),
      FilledButton(
        onPressed: () {
          final missingAnswer = widget.questions.any(
            (question) => _answerControllers[question.id]!.text.trim().isEmpty,
          );
          if (!_consented) {
            setState(() => _showConsentError = true);
            return;
          }
          if (missingAnswer) {
            setState(() => _showAnswersError = true);
            return;
          }
          Navigator.pop(
            context,
            ApplySubmission(
              phone: _phoneController.text.trim(),
              answers: [
                for (final question in widget.questions)
                  JobQuestionAnswer(
                    questionId: question.id,
                    question: question.text,
                    answer: _answerControllers[question.id]!.text.trim(),
                  ),
              ],
            ),
          );
        },
        child: Text(context.l10n.applicationsConfirmAction),
      ),
    ],
  );
}
