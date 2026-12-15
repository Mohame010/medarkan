import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/features/career_consultations/domain/entities/career_consultation.dart';
import 'package:medarkan/features/career_consultations/domain/entities/career_text.dart';
import 'package:medarkan/features/career_consultations/presentation/cubit/career_consultations_cubit.dart';

class CareerAdminDialog extends StatefulWidget {
  const CareerAdminDialog({required this.item, super.key});
  final CareerConsultation item;
  @override
  State<CareerAdminDialog> createState() => _CareerAdminDialogState();
}

class _CareerAdminDialogState extends State<CareerAdminDialog> {
  final _message = TextEditingController();
  String _method = 'phone';
  bool _invalid = false;
  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _save(String status) async {
    if (_message.text.trim().isNotEmpty &&
        !CareerText.valid(_message.text, min: 1, max: 2000)) {
      setState(() => _invalid = true);
      return;
    }
    final saved = await context.read<CareerConsultationsCubit>().update(
      widget.item.id,
      status,
      _message.text.trim().isEmpty ? null : _message.text,
      status == 'completed' ? _method : null,
    );
    if (saved && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.careerManage),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppTextField(
            controller: _message,
            label: context.l10n.careerTeamMessage,
            minLines: 3,
            maxLines: 6,
            maxLength: 2000,
            errorText: _invalid ? context.l10n.careerInvalidText : null,
          ),
          DropdownButtonFormField<String>(
            initialValue: _method,
            decoration: InputDecoration(
              labelText: context.l10n.careerCompletionMethod,
            ),
            items: [
              DropdownMenuItem(
                value: 'phone',
                child: Text(context.l10n.careerByPhone),
              ),
              DropdownMenuItem(
                value: 'message',
                child: Text(context.l10n.careerByMessage),
              ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _method = value);
            },
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.jobCancelAction),
      ),
      if (widget.item.status == 'submitted')
        TextButton(
          onPressed: () => _save('received'),
          child: Text(context.l10n.careerMarkReceived),
        ),
      FilledButton(
        onPressed: () => _save('completed'),
        child: Text(context.l10n.careerMarkCompleted),
      ),
    ],
  );
}
