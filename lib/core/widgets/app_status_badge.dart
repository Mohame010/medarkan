import 'package:flutter/material.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';

class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({
    required this.label,
    required this.icon,
    super.key,
    this.tone = AppTone.neutral,
    this.isLoading = false,
  });

  final String label;
  final IconData icon;
  final AppTone tone;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final (background, foreground, border) = switch (tone) {
      AppTone.primary => (
        isDark ? AppColors.successContainerDark : AppColors.softTealContainer,
        isDark ? AppColors.primaryTealLight : AppColors.primaryTealDark,
        isDark ? AppColors.primaryTeal : AppColors.primaryTeal.withAlpha(60),
      ),
      AppTone.success => (
        isDark ? AppColors.successContainerDark : AppColors.successContainerLight,
        isDark ? AppColors.successDark : AppColors.primaryTealDark,
        isDark ? AppColors.primaryTeal : AppColors.primaryTeal.withAlpha(60),
      ),
      AppTone.gold => (
        isDark ? AppColors.guildGoldContainerDark : AppColors.guildGoldContainer,
        isDark ? AppColors.guildGoldTextDark : AppColors.guildGoldText,
        isDark ? AppColors.guildGoldBorderDark : AppColors.guildGoldBorder,
      ),
      AppTone.warning => (
        isDark ? AppColors.warningContainerDark : AppColors.warningContainerLight,
        isDark ? AppColors.warningTextDark : AppColors.warningTextLight,
        isDark ? AppColors.warningBorderDark : AppColors.warningBorderLight,
      ),
      AppTone.error => (
        isDark ? AppColors.errorContainerDark : AppColors.errorContainer,
        isDark ? AppColors.errorDark : AppColors.error,
        isDark ? AppColors.errorBorderDark : AppColors.errorBorderLight,
      ),
      AppTone.neutral => (
        isDark ? AppColors.surfaceVariantDark : AppColors.tagBackground,
        isDark ? AppColors.textSecondaryDark : AppColors.tagText,
        isDark ? AppColors.outlineDark : AppColors.tagBorder,
      ),
    };

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading)
            SizedBox.square(
              dimension: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: foreground,
              ),
            )
          else
            Icon(icon, size: 14, color: foreground),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
