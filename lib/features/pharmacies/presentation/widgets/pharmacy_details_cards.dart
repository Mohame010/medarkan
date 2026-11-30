import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';

class PharmacyLocationCard extends StatelessWidget {
  const PharmacyLocationCard({
    required this.locationSet,
    required this.locked,
    required this.onPressed,
    super.key,
  });

  final bool locationSet;
  final bool locked;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIconBox(
                icon: locked ? Icons.lock_outline : Icons.location_on_outlined,
                tone: locked ? AppTone.neutral : AppTone.primary,
                size: 40,
                iconSize: 20,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      locationSet
                          ? l10n.pharmacyLocationSet
                          : l10n.pharmacyLocationNotSet,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (locked) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.pharmacyLocationLocked,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (onPressed != null) ...[
            const SizedBox(height: AppSpacing.md),
            TextButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.my_location_outlined),
              label: Text(
                locationSet
                    ? l10n.pharmacyLocationChangeAction
                    : l10n.pharmacyLocationSetAction,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class PharmacyValueCard extends StatelessWidget {
  const PharmacyValueCard({required this.values, super.key});

  final List<(String, String)> values;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppSectionCard(
      child: Column(
        children: [
          for (var i = 0; i < values.length; i++) ...[
            if (i > 0) ...[
              const SizedBox(height: AppSpacing.sm),
              const Divider(),
              const SizedBox(height: AppSpacing.sm),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    values[i].$1,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    values[i].$2,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
