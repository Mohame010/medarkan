import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/jobs/domain/entities/job_search_filters.dart';
import 'package:medarkan/features/jobs/presentation/utils/job_l10n.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';

class ActiveJobFilters extends StatelessWidget {
  const ActiveJobFilters({
    required this.filters,
    required this.governorates,
    required this.onChanged,
    this.roles = const [],
    this.onClearAll,
    super.key,
  });

  final JobSearchFilters filters;
  final List<Governorate> governorates;
  final ValueChanged<JobSearchFilters> onChanged;
  final List<String> roles;
  final VoidCallback? onClearAll;

  bool get _hasFixedRole =>
      (roles.contains('pharmacist') && !roles.contains('intern')) ||
      (roles.contains('intern') && !roles.contains('pharmacist'));

  @override
  Widget build(BuildContext context) {
    if (filters.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final language = Localizations.localeOf(context).languageCode;

    Governorate? governorate;
    for (final item in governorates) {
      if (item.id == filters.governorateId) governorate = item;
    }

    final hasActiveVisibleFilters =
        governorate != null ||
        (!_hasFixedRole && filters.targetRole != null) ||
        filters.employmentType != null ||
        filters.housing != null ||
        filters.transport != null ||
        filters.radiusKm != null;

    if (!hasActiveVisibleFilters) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.seekerJobsActiveFilters,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ),
            if (onClearAll != null && filters.activeCount > 1)
              TextButton(
                onPressed: onClearAll,
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 32),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                child: Text(
                  l10n.seekerJobsClearFilters,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.primaryTealLight
                        : AppColors.primaryTeal,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            if (governorate != null)
              _chip(
                context,
                governorate.localizedName(language),
                () => onChanged(filters.copyWith(governorateId: () => null)),
              ),
            if (filters.targetRole != null && !_hasFixedRole)
              _chip(
                context,
                jobTargetRoleLabel(l10n, filters.targetRole!),
                () => onChanged(filters.copyWith(targetRole: () => null)),
              ),
            if (filters.employmentType != null)
              _chip(
                context,
                jobEmploymentLabel(l10n, filters.employmentType!),
                () => onChanged(filters.copyWith(employmentType: () => null)),
              ),
            if (filters.housing != null)
              _chip(
                context,
                l10n.seekerJobsBooleanFilter(
                  l10n.jobHousingLabel,
                  filters.housing!
                      ? l10n.seekerJobsYesOption
                      : l10n.seekerJobsNoOption,
                ),
                () => onChanged(filters.copyWith(housing: () => null)),
              ),
            if (filters.transport != null)
              _chip(
                context,
                l10n.seekerJobsBooleanFilter(
                  l10n.jobTransportLabel,
                  filters.transport!
                      ? l10n.seekerJobsYesOption
                      : l10n.seekerJobsNoOption,
                ),
                () => onChanged(filters.copyWith(transport: () => null)),
              ),
            if (filters.radiusKm != null)
              _chip(
                context,
                l10n.seekerJobsWithinDistance(filters.radiusKm!),
                () => onChanged(filters.copyWith(radiusKm: () => null)),
              ),
          ],
        ),
      ],
    );
  }

  Widget _chip(BuildContext context, String label, VoidCallback onDeleted) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InputChip(
      backgroundColor: isDark
          ? AppColors.surfaceVariantDark
          : AppColors.softTealContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        side: BorderSide(
          color: isDark ? AppColors.outlineDark : AppColors.outlineLight,
        ),
      ),
      deleteIconColor:
          isDark ? AppColors.primaryTealLight : AppColors.primaryTeal,
      labelStyle: theme.textTheme.labelSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: isDark ? AppColors.primaryTealLight : AppColors.primaryTealDark,
      ),
      label: Text(label),
      onDeleted: onDeleted,
    );
  }
}
