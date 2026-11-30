import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/applications/presentation/utils/application_l10n.dart';

class ApplicationStatusFilter extends StatelessWidget {
  const ApplicationStatusFilter({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String?>(
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(
      labelText: context.l10n.applicationsStatusFilter,
    ),
    items: [
      DropdownMenuItem<String?>(
        value: null,
        child: Text(context.l10n.applicationsAllFilter),
      ),
      for (final status in ApplicationStatuses.values)
        DropdownMenuItem<String?>(
          value: status,
          child: Text(applicationStatusLabel(context.l10n, status)),
        ),
    ],
    onChanged: onChanged,
  );
}
