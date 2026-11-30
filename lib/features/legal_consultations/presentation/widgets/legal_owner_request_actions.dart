import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_owner_entities.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_owner_cubits.dart';

class LegalOwnerRequestBottomAction extends StatelessWidget {
  const LegalOwnerRequestBottomAction({required this.request, super.key});

  final LegalOwnerRequest request;

  @override
  Widget build(BuildContext context) {
    if (request.status == 'matched') {
      return AppButton(
        text: context.l10n.legalOwnerMarkDone,
        onPressed: context.read<LegalOwnerRequestDetailsCubit>().complete,
      );
    }
    if (request.status != 'open') return const SizedBox.shrink();
    return OutlinedButton.icon(
      onPressed: () => _confirmCancel(context),
      icon: const Icon(Icons.cancel_outlined),
      label: Text(context.l10n.legalOwnerCancel),
    );
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.legalOwnerCancel),
        content: Text(context.l10n.legalOwnerCancelWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.l10n.legalOwnerCancel),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<LegalOwnerRequestDetailsCubit>().cancel();
    }
  }
}

class LegalOwnerSectionTitle extends StatelessWidget {
  const LegalOwnerSectionTitle({
    required this.icon,
    required this.title,
    this.count,
    super.key,
  });

  final IconData icon;
  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: AppSpacing.sm),
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.titleLarge),
      ),
      if (count != null)
        Text(
          '$count',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
    ],
  );
}
