import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';

class SeekerFilterSearchHeader extends StatelessWidget {
  const SeekerFilterSearchHeader({
    required this.activeCount,
    this.onTap,
    super.key,
  });

  final int activeCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;

    return Semantics(
      button: true,
      label: l10n.seekerJobsFilterAction,
      child: AppSectionCard(
        onTap: onTap,
        borderColor: activeCount > 0 ? scheme.primary : scheme.outline,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Icon(Icons.search_rounded, color: scheme.primary, size: 22),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                l10n.seekerJobsFiltersTitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Badge(
              isLabelVisible: activeCount > 0,
              label: Text('$activeCount'),
              backgroundColor: scheme.primary,
              textColor: scheme.onPrimary,
              child: Icon(Icons.tune_rounded, color: scheme.primary, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
