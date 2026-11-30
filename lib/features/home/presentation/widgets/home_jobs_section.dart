import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/features/jobs/presentation/cubit/saved_jobs_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_state.dart';
import 'package:medarkan/features/jobs/presentation/utils/job_l10n.dart';
import 'package:medarkan/features/jobs/presentation/widgets/seeker_job_card.dart';
import 'package:medarkan/features/jobs/presentation/widgets/seeker_location_sheet.dart';

class HomeJobsSection extends StatefulWidget {
  const HomeJobsSection({this.showSavedJobsAction = true, super.key});

  final bool showSavedJobsAction;

  @override
  State<HomeJobsSection> createState() => _HomeJobsSectionState();
}

class _HomeJobsSectionState extends State<HomeJobsSection> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<SeekerJobSearchCubit>();
    if (cubit.state.status == SeekerJobSearchStatus.initial) {
      cubit.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SavedJobsCubit, SavedJobsState>(
      listenWhen: (previous, current) =>
          previous.errorCode != current.errorCode ||
          previous.lastChangedJobId != current.lastChangedJobId,
      listener: (context, state) {
        if (state.errorCode != null) {
          AppSnackBar.error(context, context.l10n.savedJobsError);
        } else if (state.lastChangedJobId != null) {
          AppSnackBar.success(
            context,
            state.lastChangeSaved == true
                ? context.l10n.savedJobsSavedSuccess
                : context.l10n.savedJobsRemovedSuccess,
          );
        }
      },
      child: BlocConsumer<SeekerJobSearchCubit, SeekerJobSearchState>(
        listenWhen: (previous, current) =>
            previous.locationStatus != current.locationStatus,
        listener: (context, state) {
          if (state.locationStatus == SeekerLocationStatus.rationale) {
            unawaited(showSeekerLocationSheet(context));
          }
        },
        builder: (context, state) {
          final l10n = context.l10n;
          final theme = Theme.of(context);
          final cubit = context.read<SeekerJobSearchCubit>();
          final isLoading =
              state.status == SeekerJobSearchStatus.initial ||
              (state.status == SeekerJobSearchStatus.loading &&
                  state.items.isEmpty);
          final isFailure =
              (state.status == SeekerJobSearchStatus.failure ||
                  state.status == SeekerJobSearchStatus.offline) &&
              state.items.isEmpty;
          final jobs = state.items.take(3).toList(growable: false);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.homeLatestJobsTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (state.items.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.homeAvailableJobsCount(state.items.length),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  TextButton.icon(
                    onPressed:
                        state.locationStatus == SeekerLocationStatus.locating
                        ? null
                        : () => cubit.applyFilters(
                            state.filters.copyWith(radiusKm: () => 25),
                          ),
                    icon: state.locationStatus == SeekerLocationStatus.locating
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.near_me_outlined, size: 18),
                    label: Text(l10n.homeNearbyJobsAction),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (isLoading)
                const AppLoadingSkeleton(rows: 3)
              else if (isFailure)
                AppStateView(
                  icon: state.status == SeekerJobSearchStatus.offline
                      ? Icons.cloud_off_outlined
                      : Icons.error_outline_rounded,
                  title: l10n.seekerJobsLoadErrorTitle,
                  body: jobErrorMessage(l10n, state.errorCode),
                  actionLabel: l10n.retryButton,
                  onAction: cubit.retry,
                )
              else if (jobs.isEmpty)
                AppStateView(
                  icon: Icons.work_off_outlined,
                  title: l10n.seekerJobsEmptyTitle,
                  body: l10n.seekerJobsEmptyBody,
                  actionLabel: l10n.retryButton,
                  onAction: cubit.retry,
                )
              else ...[
                for (final job in jobs) ...[
                  BlocBuilder<SavedJobsCubit, SavedJobsState>(
                    buildWhen: (previous, current) =>
                        previous.contains(job.id) != current.contains(job.id) ||
                        previous.actingJobId == job.id ||
                        current.actingJobId == job.id,
                    builder: (context, savedState) => SeekerJobCard(
                      key: ValueKey(job.id),
                      job: job,
                      application: state.applicationsByJob[job.id],
                      isSaved: savedState.contains(job.id),
                      isSaving: savedState.actingJobId == job.id,
                      onToggleSaved: () =>
                          context.read<SavedJobsCubit>().toggle(job),
                      onTap: () async {
                        await context.push(
                          AppRoutes.seekerJobDetailsLocation(job.id),
                        );
                        if (context.mounted) {
                          await Future.wait([
                            context
                                .read<SeekerJobSearchCubit>()
                                .refreshApplicationStatuses(),
                            context.read<SavedJobsCubit>().load(),
                          ]);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                const SizedBox(height: AppSpacing.xs),
                OutlinedButton.icon(
                  onPressed: () => context.push(AppRoutes.seekerJobs),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: Text(l10n.homeViewAllJobs),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
