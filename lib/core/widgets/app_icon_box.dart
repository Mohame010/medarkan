import 'package:flutter/material.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';

enum AppTone { primary, warning, success, error, gold, neutral }

class AppIconBox extends StatelessWidget {
  const AppIconBox({
    required this.icon,
    super.key,
    this.tone = AppTone.primary,
    this.size = 44.0,
    this.iconSize = 22.0,
  });

  final IconData icon;
  final AppTone tone;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final (background, foreground) = switch (tone) {
      AppTone.primary => (
        isDark ? AppColors.surfaceVariantDark : AppColors.softTealContainer,
        isDark ? AppColors.primaryTealLight : AppColors.primaryTeal,
      ),
      AppTone.warning => (
        isDark ? AppColors.warningContainerDark : AppColors.warningContainerLight,
        isDark ? AppColors.warningDark : AppColors.warningLight,
      ),
      AppTone.success => (
        isDark ? AppColors.successContainerDark : AppColors.successContainerLight,
        isDark ? AppColors.successDark : AppColors.successLight,
      ),
      AppTone.error => (
        isDark ? AppColors.errorContainerDark : AppColors.errorContainer,
        isDark ? AppColors.errorDark : AppColors.error,
      ),
      AppTone.gold => (
        isDark ? AppColors.guildGoldContainerDark : AppColors.guildGoldContainer,
        isDark ? AppColors.guildGoldTextDark : AppColors.guildGoldText,
      ),
      AppTone.neutral => (
        theme.colorScheme.surfaceContainerHighest,
        theme.colorScheme.onSurfaceVariant,
      ),
    };

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: foreground, size: iconSize),
    );
  }
}
