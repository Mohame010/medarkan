import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_bottom_action_bar.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/features/jobs/domain/entities/job_search_filters.dart';
import 'package:medarkan/features/jobs/presentation/utils/job_l10n.dart';
import 'package:medarkan/features/jobs/presentation/widgets/job_filter_sections.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';

Future<JobSearchFilters?> showJobFilterSheet(
  BuildContext context, {
  required JobSearchFilters filters,
  required List<Governorate> governorates,
  List<String> roles = const [],
}) => showModalBottomSheet<JobSearchFilters>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => JobFilterSheet(
    initialFilters: filters,
    governorates: governorates,
    roles: roles,
  ),
);

class JobFilterSheet extends StatefulWidget {
  const JobFilterSheet({
    required this.initialFilters,
    required this.governorates,
    this.roles = const [],
    super.key,
  });

  final JobSearchFilters initialFilters;
  final List<Governorate> governorates;
  final List<String> roles;

  @override
  State<JobFilterSheet> createState() => _JobFilterSheetState();
}

class _JobFilterSheetState extends State<JobFilterSheet> {
  late JobSearchFilters _filters;

  bool get _isPharmacistOnly =>
      widget.roles.contains('pharmacist') && !widget.roles.contains('intern');

  bool get _isInternOnly =>
      widget.roles.contains('intern') && !widget.roles.contains('pharmacist');

  @override
  void initState() {
    super.initState();
    _filters = widget.initialFilters;
    if (_isPharmacistOnly && _filters.targetRole != 'pharmacist') {
      _filters = _filters.copyWith(targetRole: () => 'pharmacist');
    } else if (_isInternOnly && _filters.targetRole != 'intern') {
      _filters = _filters.copyWith(targetRole: () => 'intern');
    }
  }

  void _resetFilters() {
    setState(() {
      if (_isPharmacistOnly) {
        _filters = const JobSearchFilters(targetRole: 'pharmacist');
      } else if (_isInternOnly) {
        _filters = const JobSearchFilters(targetRole: 'intern');
      } else {
        _filters = const JobSearchFilters();
      }
    });
  }

  List<(String?, String)> _resolveTargetRoleChoices(AppLocalizations l10n) {
    if (_isPharmacistOnly) {
      return [('pharmacist', jobTargetRoleLabel(l10n, 'pharmacist'))];
    }
    if (_isInternOnly) {
      return [('intern', jobTargetRoleLabel(l10n, 'intern'))];
    }
    return [
      (null, l10n.seekerJobsAnyOption),
      ('pharmacist', jobTargetRoleLabel(l10n, 'pharmacist')),
      ('intern', jobTargetRoleLabel(l10n, 'intern')),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final language = Localizations.localeOf(context).languageCode;
    final hasActiveFilters = !_filters.isEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: AppSpacing.sm),
        Center(
          child: Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: scheme.outline,
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.seekerJobsFiltersTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: hasActiveFilters ? _resetFilters : null,
                child: Text(l10n.seekerJobsClearFilters),
              ),
            ],
          ),
        ),
        const Divider(),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                JobFilterCard(
                  icon: Icons.location_on_outlined,
                  title: l10n.governorateLabel,
                  children: [
                    DropdownButtonFormField<int?>(
                      initialValue: _filters.governorateId,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded),
                      items: [
                        DropdownMenuItem(
                          value: null,
                          child: Text(l10n.seekerJobsAllGovernorates),
                        ),
                        ...widget.governorates.map(
                          (item) => DropdownMenuItem(
                            value: item.id,
                            child: Text(item.localizedName(language)),
                          ),
                        ),
                      ],
                      onChanged: (value) => setState(
                        () => _filters = _filters.copyWith(
                          governorateId: () => value,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l10n.seekerJobsDistanceLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    JobFilterChoiceWrap<int>(
                      value: _filters.radiusKm,
                      choices: [
                        (null, l10n.seekerJobsAnyOption),
                        for (final value in const [5, 10, 25, 50, 100])
                          (value, l10n.seekerJobsWithinDistance(value)),
                      ],
                      onSelected: (value) => setState(
                        () => _filters = _filters.copyWith(
                          radiusKm: () => value,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.seekerJobsLocationRationaleBody,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                JobFilterCard(
                  icon: Icons.work_outline_rounded,
                  title: l10n.jobTargetRoleLabel,
                  children: [
                    JobFilterChoiceWrap<String>(
                      value: _filters.targetRole,
                      choices: _resolveTargetRoleChoices(l10n),
                      onSelected: (value) => setState(
                        () => _filters = _filters.copyWith(
                          targetRole: () => value,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l10n.jobEmploymentTypeLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    JobFilterChoiceWrap<String>(
                      value: _filters.employmentType,
                      choices: [
                        (null, l10n.seekerJobsAnyOption),
                        ('full_time', jobEmploymentLabel(l10n, 'full_time')),
                        ('part_time', jobEmploymentLabel(l10n, 'part_time')),
                        ('shift', jobEmploymentLabel(l10n, 'shift')),
                      ],
                      onSelected: (value) => setState(
                        () => _filters = _filters.copyWith(
                          employmentType: () => value,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                JobFilterCard(
                  icon: Icons.card_giftcard_outlined,
                  title: l10n.jobHousingLabel,
                  children: [
                    JobFilterChoiceWrap<bool>(
                      value: _filters.housing,
                      choices: [
                        (null, l10n.seekerJobsAnyOption),
                        (true, l10n.seekerJobsYesOption),
                        (false, l10n.seekerJobsNoOption),
                      ],
                      onSelected: (value) => setState(
                        () =>
                            _filters = _filters.copyWith(housing: () => value),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l10n.jobTransportLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    JobFilterChoiceWrap<bool>(
                      value: _filters.transport,
                      choices: [
                        (null, l10n.seekerJobsAnyOption),
                        (true, l10n.seekerJobsYesOption),
                        (false, l10n.seekerJobsNoOption),
                      ],
                      onSelected: (value) => setState(
                        () => _filters = _filters.copyWith(
                          transport: () => value,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        AppBottomActionBar(
          child: AppButton(
            text: _filters.activeCount > 0
                ? '${l10n.seekerJobsApplyFilters} (${_filters.activeCount})'
                : l10n.seekerJobsApplyFilters,
            onPressed: () => Navigator.pop(context, _filters),
          ),
        ),
      ],
    );
  }
}
