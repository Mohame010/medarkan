import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/utils/app_contact_actions.dart';

Future<void> showUrgentContactDialog(BuildContext context, String phone) =>
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.urgentContact),
        content: SelectableText(
          phone,
          textDirection: ui.TextDirection.ltr,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Clipboard.setData(ClipboardData(text: phone)),
            icon: const Icon(Icons.copy_outlined),
            label: Text(context.l10n.urgentCopyPhone),
          ),
          FilledButton.icon(
            onPressed: () => AppContactActions.dial(phone),
            icon: const Icon(Icons.call_outlined),
            label: Text(context.l10n.urgentCall),
          ),
        ],
        actionsPadding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      ),
    );
