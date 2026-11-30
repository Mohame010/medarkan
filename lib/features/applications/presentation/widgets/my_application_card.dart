import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/applications/presentation/widgets/application_progress_stepper.dart';
import 'package:medarkan/features/applications/presentation/widgets/application_status_chip.dart';

class MyApplicationCard extends StatelessWidget {
  const MyApplicationCard({
    required this.application,
    required this.acting,
    required this.onWithdraw,
    this.onTap,
    super.key,
  });

  final MyApplication application;
  final bool acting;
  final VoidCallback onWithdraw;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final governorate = locale.languageCode == 'ar'
        ? application.governorateNameAr
        : application.governorateNameEn;
    final date = DateFormat.yMMMd(
      locale.toLanguageTag(),
    ).format(application.createdAt.toLocal());
    final changedDate = DateFormat.yMMMd(
      locale.toLanguageTag(),
    ).format(application.statusChangedAt.toLocal());
    final theme = Theme.of(context);

    return AppSectionCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            application.jobTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ApplicationStatusChip(status: application.status),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            application.pharmacyName,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            governorate,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            children: [
              Text(
                context.l10n.applicationsAppliedOn(date),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                context.l10n.applicationsStatusUpdatedOn(changedDate),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const Divider(),
          const SizedBox(height: AppSpacing.lg),
          ApplicationProgressStepper(status: application.status),
          if (!application.isJobAvailable) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              context.l10n.applicationsJobUnavailable,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (application.canWithdraw) ...[
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(
              onPressed: acting ? null : () => _confirmWithdraw(context),
              child: acting
                  ? const SizedBox.square(
                      dimension: AppSpacing.xl,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(context.l10n.applicationsWithdrawAction),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmWithdraw(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.applicationsWithdrawTitle),
        content: Text(dialogContext.l10n.applicationsWithdrawBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.jobCancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.applicationsWithdrawAction),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) onWithdraw();
  }
}
