import 'package:flutter/material.dart';
import 'package:medarkan/core/theme/app_spacing.dart';

class AppLoadingSkeleton extends StatelessWidget {
  const AppLoadingSkeleton({super.key, this.rows = 4});
  final int rows;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int index = 0; index < rows; index++) ...[
            if (index > 0) const SizedBox(height: AppSpacing.md),
            Container(
              height: index.isEven ? 88.0 : 104.0,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
