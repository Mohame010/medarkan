import 'package:flutter/material.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';

class JobFilterCard extends StatelessWidget {
  const JobFilterCard({
    required this.icon,
    required this.title,
    required this.children,
    super.key,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppIconBox(icon: icon, tone: AppTone.primary, size: 36, iconSize: 18),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          ...children,
        ],
      ),
    );
  }
}

class JobFilterChoiceWrap<T> extends StatelessWidget {
  const JobFilterChoiceWrap({
    required this.value,
    required this.choices,
    required this.onSelected,
    super.key,
  });

  final T? value;
  final List<(T?, String)> choices;
  final ValueChanged<T?> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: choices
          .map((choice) {
            final isSelected = value == choice.$1;
            return ChoiceChip(
              label: Text(choice.$2),
              selected: isSelected,
              showCheckmark: false,
              onSelected: (_) => onSelected(choice.$1),
              labelStyle: theme.textTheme.bodyMedium?.copyWith(
                color: isSelected
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
              backgroundColor: scheme.surfaceContainerHighest,
              selectedColor: scheme.primaryContainer,
              side: BorderSide(
                color: isSelected ? scheme.primary : scheme.outline,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
            );
          })
          .toList(growable: false),
    );
  }
}
