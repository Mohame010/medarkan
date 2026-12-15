import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_status_badge.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/applications/domain/entities/google_drive_cv_link.dart';
import 'package:medarkan/features/applications/presentation/cubit/owner_applications_cubit.dart';
import 'package:medarkan/features/applications/presentation/screens/application_cv_screen.dart';
import 'package:medarkan/features/applications/presentation/utils/application_l10n.dart';
import 'package:medarkan/features/jobs/domain/entities/job_question.dart';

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
    final governorate = language == 'ar'
        ? application.governorateNameAr
        : application.governorateNameEn;
    final university = language == 'ar'
        ? application.universityNameAr
        : application.universityNameEn;
    final divider = Divider(
      height: AppSpacing.xxl,
      thickness: 1,
      color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
    );

    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ApplicantHeader(application: application),
          divider,
          _ApplicantInfoRow(
            icon: Icons.badge_outlined,
            label: l10n.applicationsApplicantKind,
            value: applicantKindLabel(l10n, application.applicantKind),
          ),
          _ApplicantInfoRow(
            icon: Icons.location_on_outlined,
            label: l10n.seekerJobLocationLabel,
            value: governorate,
          ),
          if (university != null && university.trim().isNotEmpty)
            _ApplicantInfoRow(
              icon: Icons.school_outlined,
              label: l10n.applicationsUniversity,
              value: university,
            ),
          if (application.graduationYear != null)
            _ApplicantInfoRow(
              icon: Icons.calendar_today_outlined,
              label: l10n.applicationsGraduationYear,
              value: application.graduationYear.toString(),
              ltr: true,
            ),
          _ApplicantInfoRow(
            icon: Icons.phone_outlined,
            label: l10n.applicationsContactPhone,
            value: application.contactPhone,
            ltr: true,
          ),
          if (application.answers.isNotEmpty) ...[
            divider,
            Text(
              l10n.applicationsAnswersTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < application.answers.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              _ApplicantAnswerTile(item: application.answers[i]),
            ],
          ],
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: acting ? null : () => _openCv(context),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, AppSpacing.minTouchTarget),
            ),
            icon: const Icon(Icons.description_outlined),
            label: Text(l10n.applicationsCvOpen),
          ),
          if (application.allowedNextStatuses.isNotEmpty) ...[
            divider,
            _StatusActions(
              statuses: application.allowedNextStatuses,
              acting: acting,
              onSelect: (status) => _confirmStatus(context, status),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _openCv(BuildContext context) async {
    final l10n = context.l10n;
    final result = await context.read<OwnerApplicationsCubit>().ownerCv(
      application.id,
    );
    if (!context.mounted) return;
    final url = result.dataOrNull;
    if (result.isFailure || url == null || !GoogleDriveCvLink.isValid(url)) {
      AppSnackBar.error(context, l10n.applicationsCvUnavailable);
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ApplicationCvScreen(url: url)),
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

class _ApplicantHeader extends StatelessWidget {
  const _ApplicantHeader({required this.application});

  final OwnerApplication application;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final appliedText = l10n.applicationsAppliedOn(
      DateFormat.yMMMd(locale).format(application.createdAt.toLocal()),
    );
    final (icon, tone) = switch (application.status) {
      ApplicationStatuses.submitted => (Icons.send_outlined, AppTone.primary),
      ApplicationStatuses.shortlisted => (
        Icons.star_outline_rounded,
        AppTone.warning,
      ),
      ApplicationStatuses.hired => (
        Icons.check_circle_outline,
        AppTone.success,
      ),
      ApplicationStatuses.rejected => (Icons.cancel_outlined, AppTone.error),
      ApplicationStatuses.withdrawn => (Icons.undo_rounded, AppTone.neutral),
      _ => (Icons.info_outline, AppTone.neutral),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppIconBox(
          icon: Icons.person_outline_rounded,
          tone: AppTone.primary,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                application.applicantFullName,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                appliedText,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppStatusBadge(
                label: applicationStatusLabel(l10n, application.status),
                icon: icon,
                tone: tone,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ApplicantInfoRow extends StatelessWidget {
  const _ApplicantInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.ltr = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpacing.xxs),
            child: Icon(
              icon,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 3,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SelectableText(
                value,
                textDirection: ltr ? TextDirection.ltr : null,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplicantAnswerTile extends StatelessWidget {
  const _ApplicantAnswerTile({required this.item});

  final JobQuestionAnswer item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.question,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            item.answer,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusActions extends StatelessWidget {
  const _StatusActions({
    required this.statuses,
    required this.acting,
    required this.onSelect,
  });

  final List<String> statuses;
  final bool acting;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final status in statuses)
          switch (status) {
            ApplicationStatuses.hired => FilledButton(
              onPressed: acting ? null : () => onSelect(status),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, AppSpacing.minTouchTarget),
              ),
              child: Text(applicationStatusActionLabel(l10n, status)),
            ),
            ApplicationStatuses.rejected => OutlinedButton(
              onPressed: acting ? null : () => onSelect(status),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
                side: BorderSide(
                  color: theme.colorScheme.error.withValues(alpha: 0.5),
                ),
                minimumSize: const Size(0, AppSpacing.minTouchTarget),
              ),
              child: Text(applicationStatusActionLabel(l10n, status)),
            ),
            _ => FilledButton.tonal(
              onPressed: acting ? null : () => onSelect(status),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, AppSpacing.minTouchTarget),
              ),
              child: Text(applicationStatusActionLabel(l10n, status)),
            ),
          },
      ],
    );
  }
}
