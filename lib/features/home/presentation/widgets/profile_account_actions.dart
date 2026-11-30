import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/features/home/presentation/cubit/home_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileAccountActions extends StatefulWidget {
  const ProfileAccountActions({super.key});

  @override
  State<ProfileAccountActions> createState() => _ProfileAccountActionsState();
}

class _ProfileAccountActionsState extends State<ProfileAccountActions> {
  bool _isDeleting = false;

  Future<void> _confirmSignOut() async {
    final l10n = context.l10n;
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.signOutConfirmTitle),
        content: Text(l10n.signOutConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.signOutButton),
          ),
        ],
      ),
    );
    if (shouldSignOut == true && mounted) {
      await context.read<HomeCubit>().signOut();
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.deleteAccountConfirmTitle),
        content: Text(l10n.deleteAccountConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogCtx).colorScheme.error,
              foregroundColor: Theme.of(dialogCtx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(l10n.deleteAccountButton),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'delete-account',
        body: {'confirmation': 'DELETE_MY_ACCOUNT'},
      );
      if (!mounted) return;
      if (response.status == 200) {
        AppSnackBar.success(context, l10n.deleteAccountSuccess);
        await context.read<HomeCubit>().signOut();
      } else {
        AppSnackBar.error(context, l10n.deleteAccountError);
      }
    } catch (_) {
      if (mounted) {
        AppSnackBar.error(context, l10n.deleteAccountError);
      }
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: _confirmSignOut,
          icon: const Icon(Icons.logout_rounded, size: 20),
          label: Text(l10n.signOutButton),
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: _isDeleting ? null : _confirmDeleteAccount,
          icon: _isDeleting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  Icons.delete_forever_outlined,
                  size: 20,
                  color: theme.colorScheme.error,
                ),
          label: Text(
            l10n.deleteAccountTitle,
            style: TextStyle(color: theme.colorScheme.error),
          ),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: theme.colorScheme.error.withAlpha(120)),
          ),
        ),
      ],
    );
  }
}
