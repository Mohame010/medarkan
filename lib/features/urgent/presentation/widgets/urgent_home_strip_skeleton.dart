import 'package:flutter/material.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_shimmer.dart';

class UrgentHomeStripSkeleton extends StatelessWidget {
  const UrgentHomeStripSkeleton({required this.cardHeight, super.key});

  final double cardHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final blockColor = theme.colorScheme.surfaceContainerHighest;

    return AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _SkeletonBlock(width: 26, height: 26, radius: 6, color: blockColor),
              const SizedBox(width: AppSpacing.xs),
              _SkeletonBlock(width: 120, height: 16, radius: 4, color: blockColor),
              const Spacer(),
              _SkeletonBlock(width: 55, height: 20, radius: 10, color: blockColor),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _SkeletonBlock(width: 110, height: 18, radius: 9, color: blockColor),
          const SizedBox(height: AppSpacing.lg),
          Container(
            height: MediaQuery.textScalerOf(context).scale(cardHeight),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              border: Border.all(color: theme.colorScheme.outline),
            ),
            padding: const EdgeInsetsDirectional.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _SkeletonBlock(width: 90, height: 20, radius: 10, color: blockColor),
                    _SkeletonBlock(width: 70, height: 20, radius: 10, color: blockColor),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                _SkeletonBlock(width: 140, height: 18, radius: 4, color: blockColor),
                const SizedBox(height: AppSpacing.xs),
                _SkeletonBlock(width: 200, height: 12, radius: 4, color: blockColor),
                const SizedBox(height: AppSpacing.md),
                _SkeletonBlock(width: double.infinity, height: 54, radius: 10, color: blockColor),
                const Spacer(),
                Row(
                  children: [
                    _SkeletonBlock(width: 65, height: 34, radius: 10, color: blockColor),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: _SkeletonBlock(width: double.infinity, height: 34, radius: 10, color: blockColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.width,
    required this.height,
    required this.radius,
    required this.color,
  });

  final double width;
  final double height;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}
