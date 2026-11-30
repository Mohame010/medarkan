import 'package:flutter/material.dart';
import 'package:medarkan/core/theme/app_breakpoints.dart';
import 'package:medarkan/core/theme/app_spacing.dart';

class AppBottomActionBar extends StatelessWidget {
  const AppBottomActionBar({
    required this.child,
    super.key,
    this.maxWidth = AppBreakpoints.contentMaxWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outline),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
