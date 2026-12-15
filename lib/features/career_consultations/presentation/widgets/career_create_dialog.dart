import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/features/career_consultations/domain/entities/career_text.dart';
import 'package:medarkan/features/career_consultations/presentation/cubit/career_consultations_cubit.dart';

class CareerCreateDialog extends StatefulWidget {
  const CareerCreateDialog({required this.roles, super.key});
  final List<String> roles;
  @override
  State<CareerCreateDialog> createState() => _CareerCreateDialogState();
}

class _CareerCreateDialogState extends State<CareerCreateDialog> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  late String _role = widget.roles.first;
  bool _invalid = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!CareerText.valid(_title.text, min: 3, max: 100) ||
        !CareerText.valid(_description.text, min: 10, max: 2000)) {
      setState(() => _invalid = true);
      return;
    }
    final saved = await context.read<CareerConsultationsCubit>().create(
      _role,
      _title.text,
      _description.text,
    );
    if (saved && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.careerCreate),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.roles.length > 1)
            DropdownButtonFormField<String>(
              initialValue: _role,
              decoration: InputDecoration(
                labelText: context.l10n.careerRequestAs,
              ),
              items: [
                for (final role in widget.roles)
                  DropdownMenuItem(
                    value: role,
                    child: Text(
                      role == 'pharmacy_owner'
                          ? context.l10n.careerOwnerRole
                          : context.l10n.careerPharmacistRole,
                    ),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _role = value);
              },
            ),
          AppTextField(
            controller: _title,
            label: context.l10n.careerSubject,
            maxLength: 100,
            errorText: _invalid ? context.l10n.careerInvalidText : null,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _description,
            label: context.l10n.careerDescription,
            minLines: 4,
            maxLines: 8,
            maxLength: 2000,
            errorText: _invalid ? context.l10n.careerInvalidText : null,
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.jobCancelAction),
      ),
      FilledButton(onPressed: _submit, child: Text(context.l10n.careerSend)),
    ],
  );
}
