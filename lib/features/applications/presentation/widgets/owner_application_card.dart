import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/applications/presentation/cubit/owner_applications_cubit.dart';
import 'package:medarkan/features/applications/presentation/utils/application_l10n.dart';
import 'package:medarkan/features/applications/presentation/widgets/application_status_chip.dart';

class OwnerApplicationCard extends StatelessWidget {
  const OwnerApplicationCard({
    required this.application,
    required this.acting,
    super.key,
  });

  final OwnerApplication application;
  final bool acting;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final governorate = language == 'ar'
        ? application.governorateNameAr
        : application.governorateNameEn;
    final university = language == 'ar'
        ? application.universityNameAr
        : application.universityNameEn;

    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  application.applicantFullName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              ApplicationStatusChip(status: application.status),
            ],
          ),
          _Detail(
            label: l10n.applicationsApplicantKind,
            value: applicantKindLabel(l10n, application.applicantKind),
          ),
          if (application.answers.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.applicationsAnswersTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            for (final item in application.answers)
              _Detail(label: item.question, value: item.answer),
          ],
          _Detail(label: l10n.seekerJobLocationLabel, value: governorate),
          if (university != null)
            _Detail(label: l10n.applicationsUniversity, value: university),
          if (application.graduationYear != null)
            _Detail(
              label: l10n.applicationsGraduationYear,
              value: application.graduationYear.toString(),
              ltr: true,
            ),
          _Detail(
            label: l10n.applicationsContactPhone,
            value: application.contactPhone,
            ltr: true,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.applicationsAppliedOn(
              DateFormat.yMMMd(locale).format(application.createdAt.toLocal()),
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (application.allowedNextStatuses.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final status in application.allowedNextStatuses)
                  OutlinedButton(
                    onPressed: acting
                        ? null
                        : () => _confirmStatus(context, status),
                    child: Text(applicationStatusActionLabel(l10n, status)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmStatus(BuildContext context, String status) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.applicationsStatusConfirmTitle),
        content: Text(dialogContext.l10n.applicationsStatusConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.jobCancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              applicationStatusActionLabel(dialogContext.l10n, status),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<OwnerApplicationsCubit>().setStatus(application.id, status);
    }
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value, this.ltr = false});

  final String label;
  final String value;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: SelectableText(
              value,
              textDirection: ltr ? TextDirection.ltr : null,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
