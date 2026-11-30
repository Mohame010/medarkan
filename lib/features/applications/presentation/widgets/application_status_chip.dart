import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/applications/presentation/utils/application_l10n.dart';

class ApplicationStatusChip extends StatelessWidget {
  const ApplicationStatusChip({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, color) = switch (status) {
      ApplicationStatuses.submitted => (Icons.send_outlined, scheme.primary),
      ApplicationStatuses.shortlisted => (
        Icons.star_outline_rounded,
        scheme.tertiary,
      ),
      ApplicationStatuses.hired => (Icons.check_circle_outline, scheme.primary),
      ApplicationStatuses.rejected => (Icons.cancel_outlined, scheme.error),
      ApplicationStatuses.withdrawn => (Icons.undo_rounded, scheme.outline),
      _ => (Icons.info_outline, scheme.outline),
    };
    return Chip(
      avatar: Icon(icon, size: 20, color: color),
      label: Text(applicationStatusLabel(context.l10n, status)),
      side: BorderSide(color: color.withAlpha(80)),
      backgroundColor: color.withAlpha(20),
    );
  }
}
