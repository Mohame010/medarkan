import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';

class LegalOwnerRequestProgress extends StatelessWidget {
  const LegalOwnerRequestProgress({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final current = switch (status) {
      'matched' => 1,
      'completed' => 2,
      _ => 0,
    };
    final terminal = status == 'cancelled' || status == 'expired';
    return AppSectionCard(
      child: Column(
        children: [
          if (terminal) ...[
            _TerminalStatus(status: status),
            const SizedBox(height: AppSpacing.lg),
          ],
          _ProgressStep(
            index: 0,
            title: context.l10n.legalOwnerStatusOpen,
            body: context.l10n.legalOwnerOpenStep,
            isDone: current > 0,
            isActive: current == 0 && !terminal,
            showLine: true,
          ),
          _ProgressStep(
            index: 1,
            title: context.l10n.legalOwnerStatusMatched,
            body: context.l10n.legalOwnerMatchedStep,
            isDone: current > 1,
            isActive: current == 1,
            showLine: true,
          ),
          _ProgressStep(
            index: 2,
            title: context.l10n.legalOwnerStatusCompleted,
            body: context.l10n.legalOwnerCompletedStep,
            isDone: current == 2,
            isActive: current == 2,
            showLine: false,
          ),
        ],
      ),
    );
  }
}

class _TerminalStatus extends StatelessWidget {
  const _TerminalStatus({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(
        status == 'cancelled'
            ? Icons.cancel_outlined
            : Icons.timer_off_outlined,
        color: Theme.of(context).colorScheme.error,
      ),
      const SizedBox(width: AppSpacing.sm),
      Expanded(
        child: Text(
          status == 'cancelled'
              ? context.l10n.legalOwnerStatusCancelled
              : context.l10n.legalOwnerStatusExpired,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.error,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

class _ProgressStep extends StatelessWidget {
  const _ProgressStep({
    required this.index,
    required this.title,
    required this.body,
    required this.isDone,
    required this.isActive,
    required this.showLine,
  });

  final int index;
  final String title, body;
  final bool isDone, isActive, showLine;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final highlighted = isDone || isActive;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: AppSpacing.huge,
            child: Column(
              children: [
                Container(
                  width: AppSpacing.xxxl,
                  height: AppSpacing.xxxl,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: highlighted
                        ? colors.primary
                        : colors.surfaceContainerHighest,
                  ),
                  child: isDone
                      ? Icon(
                          Icons.check_rounded,
                          size: AppSpacing.xl,
                          color: colors.onPrimary,
                        )
                      : Text(
                          '${index + 1}',
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: highlighted
                                    ? colors.onPrimary
                                    : colors.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                ),
                if (showLine)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsetsDirectional.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      color: isDone ? colors.primary : colors.outlineVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                bottom: showLine ? AppSpacing.xxl : 0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: highlighted ? colors.primary : null,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    body,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
