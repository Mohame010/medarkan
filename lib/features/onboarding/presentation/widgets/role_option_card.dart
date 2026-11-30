import 'package:flutter/material.dart';
import 'package:medarkan/core/theme/app_spacing.dart';

class RoleOptionCard extends StatelessWidget {
  const RoleOptionCard({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.tags,
    required this.isSelected,
    required this.onTap,
    super.key,
    this.badgeText,
  });

  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final List<String> tags;
  final bool isSelected;
  final VoidCallback onTap;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final borderColor = isSelected ? scheme.primary : scheme.outline;
    final backgroundColor = isSelected
        ? scheme.primaryContainer.withAlpha(70)
        : scheme.surface;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '$title: $subtitle. $description',
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(
                color: borderColor,
                width: isSelected ? 2.0 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _RoleIcon(icon: icon, isSelected: isSelected),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            subtitle,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _SelectionIndicator(isSelected: isSelected),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (tags.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  _RoleTagsList(tags: tags),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleIcon extends StatelessWidget {
  const _RoleIcon({required this.icon, required this.isSelected});

  final IconData icon;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 44.0,
      height: 44.0,
      decoration: BoxDecoration(
        color: isSelected ? scheme.primary : scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Icon(
        icon,
        size: 22.0,
        color: isSelected ? scheme.onPrimary : scheme.onPrimaryContainer,
      ),
    );
  }
}

class _SelectionIndicator extends StatelessWidget {
  const _SelectionIndicator({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 24.0,
      height: 24.0,
      margin: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? scheme.primary : scheme.outline,
          width: 2.0,
        ),
        color: isSelected ? scheme.primary : Colors.transparent,
      ),
      child: isSelected
          ? Icon(Icons.check, size: 16.0, color: scheme.onPrimary)
          : null,
    );
  }
}

class _RoleTagsList extends StatelessWidget {
  const _RoleTagsList({required this.tags});

  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: tags
          .map(
            (tag) => Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(color: scheme.outline),
              ),
              child: Text(
                tag,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          )
          .toList(growable: false),
    );
  }
}
