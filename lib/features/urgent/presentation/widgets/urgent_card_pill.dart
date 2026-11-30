import 'package:flutter/material.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';

class UrgentCardPill extends StatelessWidget {
  const UrgentCardPill({
    required this.icon,
    required this.text,
    this.highlighted = false,
    super.key,
  });

  final IconData icon;
  final String text;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: highlighted && isDark
            ? AppColors.primaryTealLight.withAlpha(28)
            : isDark
            ? AppColors.surfaceVariantDark
            : AppColors.surfaceVariantLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        border: Border.all(
          color: highlighted && isDark
              ? AppColors.primaryTealLight.withAlpha(150)
              : isDark
              ? AppColors.outlineDark
              : AppColors.outlineLight,
        ),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Icon(
                icon,
                size: 12,
                color: highlighted && isDark
                    ? AppColors.primaryTealLight
                    : isDark
                    ? AppColors.primaryTealLight
                    : AppColors.primaryTeal,
              ),
            ),
            const TextSpan(text: '  '),
            TextSpan(text: text),
          ],
        ),
        style: theme.textTheme.labelSmall?.copyWith(
          fontSize: 11,
          fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
          color: highlighted && isDark ? AppColors.textPrimaryDark : null,
        ),
      ),
    );
  }
}
