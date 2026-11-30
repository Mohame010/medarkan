import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';

class PharmacyStatusChip extends StatelessWidget {
  const PharmacyStatusChip({required this.status, super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final (label, icon, color) = switch (status) {
      'verified' => (
        l10n.pharmacyStatusVerified,
        Icons.verified_outlined,
        scheme.primary,
      ),
      'pending' => (
        l10n.pharmacyStatusPending,
        Icons.schedule_outlined,
        scheme.tertiary,
      ),
      'rejected' => (
        l10n.pharmacyStatusRejected,
        Icons.error_outline,
        scheme.error,
      ),
      _ => (
        l10n.pharmacyStatusUnverified,
        Icons.shield_outlined,
        scheme.secondary,
      ),
    };
    return Semantics(
      label: l10n.pharmacyStatusSemantics(label),
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(label, style: Theme.of(context).textTheme.labelLarge),
            ),
          ],
        ),
      ),
    );
  }
}
