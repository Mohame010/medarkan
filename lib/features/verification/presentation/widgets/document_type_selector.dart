import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/presentation/utils/verification_l10n_extensions.dart';

class DocumentTypeSelector extends StatelessWidget {
  const DocumentTypeSelector({
    required this.selectedType,
    required this.allowedTypes,
    required this.onChanged,
    super.key,
  });

  final VerificationDocumentType selectedType;
  final List<VerificationDocumentType> allowedTypes;
  final ValueChanged<VerificationDocumentType> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    // Keep `internCard` in the domain model for backwards compatibility with
    // existing requests, but do not expose it as a selectable option.
    final visibleTypes = VerificationDocumentType.values.where(
      (type) => type != VerificationDocumentType.internCard,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: visibleTypes
          .map((type) {
            final isSelected = type == selectedType;
            final isEnabled = allowedTypes.contains(type);
            return Padding(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
              child: _OptionTile(
                title: type.label(l10n),
                icon: type == VerificationDocumentType.enrollmentCertificate
                    ? Icons.school_outlined
                    : Icons.badge_outlined,
                isSelected: isSelected,
                isEnabled: isEnabled,
                onTap: isEnabled ? () => onChanged(type) : null,
              ),
            );
          })
          .toList(growable: false),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.isEnabled,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool isSelected;
  final bool isEnabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = isSelected
        ? AppColors.primaryTeal
        : (isDark ? AppColors.surfaceVariantDark : AppColors.inputBackground);

    final foregroundColor = !isEnabled
        ? (isDark ? AppColors.textSecondaryDark : AppColors.textMutedLight)
        : isSelected
        ? Colors.white
        : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight);

    return Semantics(
      enabled: isEnabled,
      selected: isSelected,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(
                color: isSelected
                    ? AppColors.primaryTeal
                    : (isDark ? AppColors.outlineDark : AppColors.outlineLight),
                width: isSelected ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: foregroundColor, size: 20.0),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: foregroundColor,
                    ),
                  ),
                ),
                if (isSelected)
                  const Icon(
                    Icons.check_circle,
                    color: Colors.white,
                    size: 20.0,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
