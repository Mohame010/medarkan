import 'package:flutter/material.dart';
import 'package:medarkan/core/theme/app_spacing.dart';

class AppSectionCard extends StatelessWidget {
  const AppSectionCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsetsDirectional.all(AppSpacing.lg),
    this.onTap,
    this.backgroundColor,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final outlineColor = borderColor ?? theme.colorScheme.outline;
    final surfaceColor = backgroundColor ?? theme.colorScheme.surface;

    final cardContent = Padding(padding: padding, child: child);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: outlineColor),
      ),
      child: onTap != null
          ? InkWell(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              onTap: onTap,
              child: cardContent,
            )
          : cardContent,
    );
  }
}
