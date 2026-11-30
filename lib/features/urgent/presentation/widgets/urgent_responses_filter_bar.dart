import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';

enum UrgentResponseFilter { all, chosen, pending }

class UrgentResponsesFilterBar extends StatelessWidget {
  const UrgentResponsesFilterBar({
    required this.selected,
    required this.allCount,
    required this.chosenCount,
    required this.pendingCount,
    required this.onSelected,
    super.key,
  });

  final UrgentResponseFilter selected;
  final int allCount;
  final int chosenCount;
  final int pendingCount;
  final ValueChanged<UrgentResponseFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _ResponsesFilterChip(
            isSelected: selected == UrgentResponseFilter.all,
            label: l10n.urgentFilterAll,
            count: allCount,
            onTap: () => onSelected(UrgentResponseFilter.all),
          ),
          const SizedBox(width: AppSpacing.sm),
          _ResponsesFilterChip(
            isSelected: selected == UrgentResponseFilter.chosen,
            label: l10n.urgentFilterChosen,
            count: chosenCount,
            onTap: () => onSelected(UrgentResponseFilter.chosen),
          ),
          const SizedBox(width: AppSpacing.sm),
          _ResponsesFilterChip(
            isSelected: selected == UrgentResponseFilter.pending,
            label: l10n.urgentFilterPending,
            count: pendingCount,
            onTap: () => onSelected(UrgentResponseFilter.pending),
          ),
        ],
      ),
    );
  }
}

class _ResponsesFilterChip extends StatelessWidget {
  const _ResponsesFilterChip({
    required this.isSelected,
    required this.label,
    required this.count,
    required this.onTap,
  });

  final bool isSelected;
  final String label;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final selectedBg = isDark
        ? AppColors.primaryTealDark.withAlpha(50)
        : AppColors.softTealContainer;
    final selectedBorder =
        isDark ? AppColors.primaryTealLight : AppColors.primaryTeal;
    final unselectedBorder =
        isDark ? AppColors.outlineDark : AppColors.outlineLight;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '$label, $count',
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSpacing.minTouchTarget,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: isSelected ? selectedBg : Colors.transparent,
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              border: Border.all(
                color: isSelected ? selectedBorder : unselectedBorder,
                width: isSelected ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? (isDark
                            ? AppColors.primaryTealLight
                            : AppColors.primaryTealDark)
                        : null,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? (isDark
                            ? AppColors.primaryTealLight.withAlpha(40)
                            : AppColors.primaryTeal.withAlpha(30))
                        : (isDark
                            ? AppColors.surfaceVariantDark
                            : AppColors.surfaceVariantLight),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  ),
                  child: Text(
                    '$count',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
