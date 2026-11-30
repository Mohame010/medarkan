import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';

class AdminLeaseBanner extends StatelessWidget {
  const AdminLeaseBanner({required this.remaining, super.key});
  final Duration remaining;

  @override
  Widget build(BuildContext context) {
    final urgent = remaining <= const Duration(minutes: 2);
    final minutes = remaining.inMinutes.toString().padLeft(2, '0');
    final seconds = (remaining.inSeconds % 60).toString().padLeft(2, '0');
    final time = '$minutes:$seconds';
    final text = urgent
        ? context.l10n.adminLeaseEnding(time)
        : context.l10n.adminLeaseRemaining(time);
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: urgent,
      label: text,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: urgent
              ? colors.errorContainer
              : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Row(
          children: [
            Icon(
              Icons.timer_outlined,
              color: urgent ? colors.error : colors.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: urgent ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
