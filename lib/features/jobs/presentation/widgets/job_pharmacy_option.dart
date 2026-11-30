import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';

class JobPharmacyOption extends StatelessWidget {
  const JobPharmacyOption({
    required this.pharmacy,
    required this.selected,
    required this.locked,
    required this.onSelected,
    required this.onEligibilityChanged,
    super.key,
  });

  final Pharmacy pharmacy;
  final bool selected;
  final bool locked;
  final ValueChanged<String> onSelected;
  final Future<void> Function() onEligibilityChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final canPublish = pharmacy.status == 'verified' && pharmacy.locationSet;

    final borderColor = selected
        ? (isDark ? AppColors.primaryTealLight : AppColors.primaryTeal)
        : (isDark ? AppColors.outlineDark : AppColors.outlineLight);

    final backgroundColor = selected
        ? (isDark
            ? AppColors.surfaceVariantDark
            : AppColors.softTealContainer.withAlpha(80))
        : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: borderColor, width: selected ? 1.5 : 1.0),
      ),
      color: backgroundColor,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              onTap: canPublish && !locked ? () => onSelected(pharmacy.id) : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  children: [
                    Icon(
                      selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: selected
                          ? (isDark
                              ? AppColors.primaryTealLight
                              : AppColors.primaryTeal)
                          : (isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textMutedLight),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        pharmacy.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                          color: canPublish
                              ? (isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimaryLight)
                              : (isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textMutedLight),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!canPublish) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                pharmacy.status != 'verified'
                    ? context.l10n.jobPharmacyNotVerified
                    : context.l10n.jobPharmacyNoLocation,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark ? AppColors.error : AppColors.error,
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () async {
                    await context.push(
                      pharmacy.status != 'verified'
                          ? AppRoutes.pharmacyVerificationLocation(pharmacy.id)
                          : AppRoutes.pharmacyLocationLocation(pharmacy.id),
                    );
                    if (context.mounted) await onEligibilityChanged();
                  },
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                  label: Text(
                    pharmacy.status != 'verified'
                        ? context.l10n.jobVerifyPharmacyAction
                        : context.l10n.jobSetLocationAction,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
