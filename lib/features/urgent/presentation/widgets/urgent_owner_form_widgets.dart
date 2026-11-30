import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';

class UrgentDurationChips extends StatelessWidget {
  const UrgentDurationChips({
    required this.selected,
    required this.onSelect,
    this.startsAt,
    super.key,
  });

  final int selected;
  final ValueChanged<int> onSelect;
  final DateTime? startsAt;

  String _chipLabel(BuildContext context, int hours) {
    final l10n = context.l10n;
    final base = hours >= 24
        ? l10n.urgentDurationDays(hours ~/ 24)
        : l10n.urgentDuration(hours);
    if (startsAt == null) return base;
    final endsAt = startsAt!.add(Duration(hours: hours));
    final timeStr = DateFormat.jm(l10n.localeName).format(endsAt);
    return l10n.urgentDurationEndsAt(base, timeStr);
  }

  String _helpText(BuildContext context, int hours) {
    final l10n = context.l10n;
    return switch (hours) {
      2 => l10n.urgentDuration2Help,
      4 => l10n.urgentDuration4Help,
      8 => l10n.urgentDuration8Help,
      12 => l10n.urgentDuration12Help,
      _ => l10n.urgentMultiDayHelp,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final hours in const [2, 4, 8, 12, 24, 48, 72])
              ChoiceChip(
                label: Text(_chipLabel(context, hours)),
                selected: selected == hours,
                onSelected: (_) => onSelect(hours),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
          child: Text(
            _helpText(context, selected),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class UrgentShiftSummaryCard extends StatelessWidget {
  const UrgentShiftSummaryCard({
    required this.startsAt,
    required this.durationHours,
    super.key,
  });

  final DateTime startsAt;
  final int durationHours;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final endsAt = startsAt.add(Duration(hours: durationHours));
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = l10n.localeName;
    final startFormatted = DateFormat.yMMMd(locale).add_jm().format(startsAt);
    final endFormatted = DateFormat.yMMMd(locale).add_jm().format(endsAt);

    return AppSectionCard(
      backgroundColor: scheme.primaryContainer.withAlpha(60),
      borderColor: scheme.primary.withAlpha(65),
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.schedule_outlined, size: 18, color: scheme.primary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                l10n.urgentShiftSummary,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _ShiftTimingRow(label: l10n.urgentShiftFrom, value: startFormatted),
          const SizedBox(height: AppSpacing.xs),
          _ShiftTimingRow(label: l10n.urgentShiftTo, value: endFormatted),
        ],
      ),
    );
  }
}

class _ShiftTimingRow extends StatelessWidget {
  const _ShiftTimingRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          '$label: ',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class UrgentFeeSliderCard extends StatelessWidget {
  const UrgentFeeSliderCard({
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
    super.key,
  });

  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final currency = l10n.localeName == 'ar' ? 'ج.م' : 'EGP';

    return AppSectionCard(
      backgroundColor: scheme.surfaceContainerHighest.withAlpha(90),
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.tune_rounded),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.urgentAdjustFee,
                  style: theme.textTheme.labelLarge,
                ),
              ),
              Text(
                '${value.round()} $currency',
                textDirection: TextDirection.ltr,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            label: '${value.round()}',
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class UrgentCreationStatusCard extends StatelessWidget {
  const UrgentCreationStatusCard({
    required this.creation,
    required this.onlinePaymentsEnabled,
    required this.isOpeningPayment,
    required this.onOpenPayment,
    super.key,
  });

  final UrgentCreation creation;
  final bool onlinePaymentsEnabled;
  final bool isOpeningPayment;
  final VoidCallback onOpenPayment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AppSectionCard(
      borderColor: creation.paymentStatus == 'awaiting'
          ? scheme.primary.withAlpha(80)
          : scheme.outline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                creation.requiresOnlinePayment
                    ? Icons.payment_outlined
                    : Icons.check_circle_outline,
                color: creation.requiresOnlinePayment
                    ? scheme.primary
                    : scheme.secondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  creation.requiresOnlinePayment
                      ? l10n.urgentPaymentPending
                      : l10n.urgentLiveLabel,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (onlinePaymentsEnabled && creation.requiresOnlinePayment) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.fawaterakSecureCheckout,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              text: l10n.fawaterakCompletePayment,
              onPressed: isOpeningPayment ? null : onOpenPayment,
            ),
          ],
        ],
      ),
    );
  }
}
