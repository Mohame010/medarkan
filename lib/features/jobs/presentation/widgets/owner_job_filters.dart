import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/jobs/domain/entities/job_page.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_list_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_list_state.dart';

class OwnerJobFilters extends StatelessWidget {
  const OwnerJobFilters({required this.state, super.key});

  final JobListState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.pharmacies.isNotEmpty) ...[
          DropdownButtonFormField<String?>(
            value: state.pharmacyId,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.jobPharmacyLabel,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
            ),
            items: [
              DropdownMenuItem(value: null, child: Text(l10n.jobsAllPharmacies)),
              ...state.pharmacies.map(
                (item) =>
                    DropdownMenuItem(value: item.id, child: Text(item.name)),
              ),
            ],
            onChanged: context.read<JobListCubit>().setPharmacy,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: JobListFilter.values.map((filter) {
              final label = switch (filter) {
                JobListFilter.all => l10n.jobsAllFilter,
                JobListFilter.open => l10n.jobsOpenFilter,
                JobListFilter.closed => l10n.jobsClosedFilter,
                JobListFilter.expired => l10n.jobsExpiredFilter,
              };
              final isSelected = state.filter == filter;
              return Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                child: FilterChip(
                  label: Text(label),
                  selected: isSelected,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  ),
                  onSelected: (_) =>
                      context.read<JobListCubit>().setFilter(filter),
                ),
              );
            }).toList(growable: false),
          ),
        ),
      ],
    );
  }
}

