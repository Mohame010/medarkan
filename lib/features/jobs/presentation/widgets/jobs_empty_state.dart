import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';

class JobsEmptyState extends StatelessWidget {
  const JobsEmptyState({required this.pharmacies, super.key});
  final List<Pharmacy> pharmacies;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final verified = pharmacies.any((item) => item.status == 'verified');
    final located = pharmacies.any(
      (item) => item.status == 'verified' && item.locationSet,
    );
    final activeStep = !verified ? 0 : !located ? 1 : 2;
    final labels = [
      l10n.jobsEmptyVerifyStep,
      l10n.jobsEmptyLocationStep,
      l10n.jobsEmptyPostStep,
    ];
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.work_outline, size: AppSpacing.huge),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.jobsEmptyTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.jobsEmptyBody, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.xxl),
            for (var index = 0; index < labels.length; index++)
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
                child: Row(
                  children: [
                    Icon(
                      index < activeStep
                          ? Icons.check_circle_outline
                          : index == activeStep
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: index == activeStep
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: Text(labels[index])),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
