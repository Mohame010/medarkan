import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/core/widgets/app_section_header.dart';
import 'package:medarkan/features/applications/presentation/cubit/my_applications_cubit.dart';
import 'package:medarkan/features/applications/presentation/widgets/my_application_card.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';
import 'package:medarkan/features/jobs/presentation/cubit/saved_jobs_cubit.dart';
import 'package:medarkan/features/jobs/presentation/utils/job_l10n.dart';

class HomeApplicationPreview extends StatelessWidget {
  const HomeApplicationPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyApplicationsCubit, MyApplicationsState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.items != current.items ||
          previous.actingApplicationId != current.actingApplicationId,
      builder: (context, state) {
        final loading =
            state.status == ApplicationsListStatus.initial ||
            (state.status == ApplicationsListStatus.loading &&
                state.items.isEmpty);
        if (!loading && state.items.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSectionHeader(
                title: context.l10n.applicationsMyTitle,
                actionLabel: context.l10n.homeSectionViewAll,
                onAction: () => context.push(AppRoutes.myApplications),
              ),
              const SizedBox(height: AppSpacing.md),
              if (loading)
                const AppLoadingSkeleton(rows: 2)
              else
                MyApplicationCard(
                  application: state.items.first,
                  acting: state.actingApplicationId == state.items.first.id,
                  onTap: state.items.first.isJobAvailable
                      ? () => context.push(
                          AppRoutes.seekerJobDetailsLocation(
                            state.items.first.jobId,
                          ),
                        )
                      : null,
                  onWithdraw: () => context
                      .read<MyApplicationsCubit>()
                      .withdraw(state.items.first.id),
                ),
            ],
          ),
        );
      },
    );
  }
}

class HomeSavedJobsPreview extends StatelessWidget {
  const HomeSavedJobsPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SavedJobsCubit, SavedJobsState>(
      buildWhen: (previous, current) =>
          previous.status != current.status || previous.jobs != current.jobs,
      builder: (context, state) {
        if (state.status == SavedJobsStatus.initial ||
            (state.status == SavedJobsStatus.loading && state.jobs.isEmpty)) {
          return const AppLoadingSkeleton(rows: 2);
        }
        if (state.jobs.isEmpty) return const SizedBox.shrink();

        final jobs = state.jobs.values.take(3).toList(growable: false);
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSectionHeader(
                title: context.l10n.savedJobsTitle,
                actionLabel: context.l10n.homeSectionViewAll,
                onAction: () => context.push(AppRoutes.savedJobs),
              ),
              const SizedBox(height: AppSpacing.md),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cardWidth = constraints.maxWidth - AppSpacing.xxxl;
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var index = 0; index < jobs.length; index++) ...[
                          SizedBox(
                            width: cardWidth,
                            child: _SavedJobPreviewCard(job: jobs[index]),
                          ),
                          if (index != jobs.length - 1)
                            const SizedBox(width: AppSpacing.md),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SavedJobPreviewCard extends StatelessWidget {
  const _SavedJobPreviewCard({required this.job});

  final SeekerJob job;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final location = [
      job.governorateName(languageCode),
      if (job.area?.isNotEmpty == true) job.area!,
    ].join('، ');

    return AppSectionCard(
      onTap: () => context.push(AppRoutes.seekerJobDetailsLocation(job.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            job.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            job.pharmacyName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _PreviewFact(icon: Icons.place_outlined, label: location),
          const SizedBox(height: AppSpacing.xs),
          _PreviewFact(
            icon: Icons.schedule_outlined,
            label: jobEmploymentLabel(context.l10n, job.employmentType),
          ),
        ],
      ),
    );
  }
}

class _PreviewFact extends StatelessWidget {
  const _PreviewFact({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 15, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
