import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/features/applications/presentation/widgets/apply_dialog.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';
import 'package:medarkan/features/applications/domain/entities/google_drive_cv_link.dart';

class ApplyScreen extends StatefulWidget {
  const ApplyScreen({required this.questions, super.key});

  final List<JobQuestion> questions;

  @override
  State<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends State<ApplyScreen> {
  final _phoneController = TextEditingController();
  final _cvController = TextEditingController();
  late final Map<String, TextEditingController> _answerControllers = {
    for (final question in widget.questions)
      question.id: TextEditingController(),
  };
  bool _consented = false;
  bool _showConsentError = false;
  bool _showAnswersError = false;
  bool _showCvError = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _cvController.dispose();
    for (final controller in _answerControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    final missingAnswer = widget.questions.any(
      (question) => _answerControllers[question.id]!.text.trim().isEmpty,
    );
    setState(() {
      _showConsentError = !_consented;
      _showAnswersError = missingAnswer;
      _showCvError = !GoogleDriveCvLink.isValid(_cvController.text);
    });
    if (!_consented || missingAnswer || _showCvError) return;

    Navigator.of(context).pop(
      ApplySubmission(
        phone: _phoneController.text.trim(),
        cvUrl: _cvController.text.trim(),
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
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.applicationsApplyTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.applicationsApplyTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.applicationsConsent),
              const SizedBox(height: AppSpacing.xl),
              AppTextField(
                controller: _phoneController,
                label: l10n.applicationsPhoneLabel,
                helperText: l10n.applicationsPhoneHelper,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.applicationsCvDriveHint),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                controller: _cvController,
                label: l10n.applicationsCvLabel,
                keyboardType: TextInputType.url,
                textDirection: TextDirection.ltr,
                maxLength: 300,
                errorText: _showCvError ? l10n.applicationsCvInvalid : null,
              ),
              if (widget.questions.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xxl),
                Text(
                  l10n.applicationsQuestionsRequired,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                for (final question in widget.questions) ...[
                  AppTextField(
                    controller: _answerControllers[question.id],
                    label: question.text,
                    isRequired: true,
                    minLines: 3,
                    maxLines: 6,
                    maxLength: 500,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (_showAnswersError)
                  Text(
                    l10n.applicationsAnswersRequired,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
              ],
              const SizedBox(height: AppSpacing.lg),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _consented,
                title: Text(l10n.applicationsConsent),
                onChanged: (value) => setState(() {
                  _consented = value ?? false;
                  if (_consented) _showConsentError = false;
                }),
              ),
              if (_showConsentError)
                Text(
                  l10n.applicationsConsentRequired,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          AppSpacing.md,
        ),
        child: AppButton(
          text: l10n.applicationsConfirmAction,
          onPressed: _submit,
        ),
      ),
    );
  }
}
