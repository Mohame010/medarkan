import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/applications/presentation/utils/application_l10n.dart';

class ApplicationProgressStepper extends StatelessWidget {
  const ApplicationProgressStepper({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final terminal =
        status == ApplicationStatuses.hired ||
        status == ApplicationStatuses.rejected ||
        status == ApplicationStatuses.withdrawn;
    final reachedReview = status != ApplicationStatuses.withdrawn;
    final finalLabel = terminal
        ? applicationStatusLabel(l10n, status)
        : l10n.applicationsProgressDecisionStep;
    final hint = switch (status) {
      ApplicationStatuses.shortlisted =>
        l10n.applicationsProgressShortlistedHint,
      ApplicationStatuses.hired => l10n.applicationsProgressHiredHint,
      ApplicationStatuses.rejected => l10n.applicationsProgressRejectedHint,
      ApplicationStatuses.withdrawn => l10n.applicationsProgressWithdrawnHint,
      _ => l10n.applicationsProgressSubmittedHint,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.applicationsProgressTitle,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.md),
        _ProgressStep(
          label: l10n.applicationsStatusSubmitted,
          state: _StepState.complete,
        ),
        _ProgressStep(
          label: status == ApplicationStatuses.shortlisted
              ? l10n.applicationsStatusShortlisted
              : l10n.applicationsProgressReviewStep,
          state: terminal
              ? _StepState.complete
              : reachedReview
              ? _StepState.current
              : _StepState.inactive,
        ),
        _ProgressStep(
          label: finalLabel,
          state: terminal ? _StepState.current : _StepState.inactive,
          isLast: true,
          isError:
              status == ApplicationStatuses.rejected ||
              status == ApplicationStatuses.withdrawn,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          hint,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

enum _StepState { complete, current, inactive }

class _ProgressStep extends StatelessWidget {
  const _ProgressStep({
    required this.label,
    required this.state,
    this.isLast = false,
    this.isError = false,
  });

  final String label;
  final _StepState state;
  final bool isLast;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isError && state == _StepState.current
        ? theme.colorScheme.error
        : state == _StepState.inactive
        ? theme.colorScheme.outline
        : theme.colorScheme.primary;
    final filled = state != _StepState.inactive;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: AppSpacing.xxl,
              height: AppSpacing.xxl,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled ? color : Colors.transparent,
                border: Border.all(color: color, width: 2),
              ),
              child: filled
                  ? Icon(
                      state == _StepState.complete
                          ? Icons.check_rounded
                          : Icons.circle,
                      size: AppSpacing.md,
                      color: isError
                          ? theme.colorScheme.onError
                          : theme.colorScheme.onPrimary,
                    )
                  : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: AppSpacing.xxl,
                color: state == _StepState.complete
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outlineVariant,
              ),
          ],
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: state == _StepState.inactive
                    ? theme.colorScheme.onSurfaceVariant
                    : null,
                fontWeight: filled ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
