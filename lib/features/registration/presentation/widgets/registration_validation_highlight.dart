import 'package:flutter/material.dart';
import 'package:medarkan/core/theme/app_spacing.dart';

class RegistrationValidationHighlight extends StatelessWidget {
  const RegistrationValidationHighlight({
    required this.highlighted,
    required this.child,
    super.key,
  });

  final bool highlighted;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: highlighted
            ? errorColor.withValues(alpha: 0.06)
            : Colors.transparent,
        border: Border.all(
          color: highlighted
              ? errorColor.withValues(alpha: 0.32)
              : Colors.transparent,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: child,
    );
  }
}
