import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_owner_cubit.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_contact_dialog.dart';

abstract final class UrgentOwnerDialogs {
  static Future<void> confirmCancel(BuildContext context, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.urgentCancelRequest),
        content: Text(dialogContext.l10n.urgentCancelConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.urgentCancelRequest),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<UrgentOwnerCubit>().cancel(id);
    }
  }

  static Future<void> confirmDeleteHistory(
    BuildContext context,
    String id,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.urgentDeleteHistory),
        content: Text(dialogContext.l10n.urgentDeleteHistoryConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.cancelButton),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.urgentDeleteHistory),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<UrgentOwnerCubit>().deleteHistoryRecord(id);
    }
  }

  static Future<void> showResponderContact(
    BuildContext context,
    String responseId,
  ) async {
    final result = await context.read<UrgentOwnerCubit>().responseContact(
      responseId,
    );
    if (!context.mounted) return;
    final phone = result.dataOrNull;
    if (phone == null) {
      AppSnackBar.error(context, context.l10n.urgentContactUnavailable);
      return;
    }
    await showUrgentContactDialog(context, phone);
  }

  static Future<void> confirmChooseAndShowContact(
    BuildContext context,
    String responseId,
    String applicantName,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.urgentChooseConfirmTitle),
        content: Text(dialogContext.l10n.urgentChooseConfirmBody(applicantName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.urgentChooseApplicant),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final phone = await context.read<UrgentOwnerCubit>().chooseAndGetContact(
      responseId,
    );
    if (!context.mounted || phone == null) return;
    await showUrgentContactDialog(context, phone);
  }
}
