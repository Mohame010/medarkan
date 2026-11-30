import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/presentation/urgent_l10n.dart';

class UrgentResponseCard extends StatelessWidget {
  const UrgentResponseCard({
    required this.response,
    required this.onContact,
    required this.onWithdraw,
    super.key,
  });

  final UrgentMyResponse response;
  final VoidCallback onContact;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    final isChosen = response.isChosen;

    final borderColor = isChosen
        ? AppColors.guildGoldBorder
        : (isDark ? AppColors.outlineDark : AppColors.outlineLight);

    final backgroundColor = isChosen
        ? (isDark ? AppColors.surfaceDark : AppColors.surfaceLight)
        : null;

    final formattedDate = DateFormat.yMMMd(
      l10n.localeName,
    ).add_jm().format(response.startsAt.toLocal());

    return Card(
      elevation: isChosen ? 1 : 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: borderColor, width: isChosen ? 1.8 : 1.0),
      ),
      color: backgroundColor,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              response.pharmacyName,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textMutedLight,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    response.area,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Icon(
                  Icons.schedule_outlined,
                  size: 16,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textMutedLight,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  formattedDate,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textMutedLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.lg),
            _UrgentResponseProgress(status: response.status),
            if (isChosen) ...[
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 44,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: isDark
                        ? theme.colorScheme.primary
                        : AppColors.primaryTeal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  onPressed: onContact,
                  icon: const Icon(Icons.phone_in_talk_rounded, size: 18),
                  label: Text(
                    l10n.urgentContact,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ] else if (response.status == 'submitted') ...[
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 40,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  onPressed: onWithdraw,
                  child: Text(l10n.urgentWithdraw),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _UrgentResponseProgress extends StatelessWidget {
  const _UrgentResponseProgress({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final terminal =
        status == 'chosen' || status == 'rejected' || status == 'withdrawn';
    final isError = status == 'rejected' || status == 'withdrawn';
    final hint = switch (status) {
      'chosen' => l10n.urgentResponseChosenHint,
      'rejected' => l10n.urgentResponseRejectedHint,
      'withdrawn' => l10n.urgentResponseWithdrawnHint,
      _ => l10n.urgentResponseSentHint,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.urgentResponseProgressTitle,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _UrgentProgressStep(label: l10n.urgentResponseSentStep, complete: true),
        _UrgentProgressStep(
          label: l10n.urgentResponseReviewStep,
          complete: terminal && status != 'withdrawn',
          current: !terminal,
        ),
        _UrgentProgressStep(
          label: terminal
              ? urgentResponseStatusMessage(l10n, status)
              : l10n.urgentResponseResultStep,
          current: terminal,
          isError: isError,
          isLast: true,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          hint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _UrgentProgressStep extends StatelessWidget {
  const _UrgentProgressStep({
    required this.label,
    this.complete = false,
    this.current = false,
    this.isError = false,
    this.isLast = false,
  });

  final String label;
  final bool complete;
  final bool current;
  final bool isError;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = complete || current;
    final color = isError && current
        ? theme.colorScheme.error
        : active
        ? theme.colorScheme.primary
        : theme.colorScheme.outline;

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
                color: active ? color : Colors.transparent,
                border: Border.all(color: color, width: 2),
              ),
              child: active
                  ? Icon(
                      complete ? Icons.check_rounded : Icons.circle,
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
                color: complete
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
                color: active ? null : theme.colorScheme.onSurfaceVariant,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                height: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
