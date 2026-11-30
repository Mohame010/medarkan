import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/features/jobs/presentation/cubit/saved_jobs_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_state.dart';
import 'package:medarkan/features/jobs/presentation/utils/job_l10n.dart';
import 'package:medarkan/features/jobs/presentation/widgets/active_job_filters.dart';
import 'package:medarkan/features/jobs/presentation/widgets/seeker_filter_search_header.dart';
import 'package:medarkan/features/jobs/presentation/widgets/seeker_job_card.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_home_strip.dart';

class SeekerJobBrowseBody extends StatelessWidget {
  const SeekerJobBrowseBody({
    required this.state,
    required this.scrollController,
    this.onOpenFilters,
    super.key,
  });

  final SeekerJobSearchState state;
  final ScrollController scrollController;
  final VoidCallback? onOpenFilters;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SeekerJobSearchCubit>();
    final theme = Theme.of(context);
    final l10n = context.l10n;

    if (state.status == SeekerJobSearchStatus.initial ||
        (state.status == SeekerJobSearchStatus.loading &&
            state.items.isEmpty)) {
      return const Padding(
        padding: EdgeInsetsDirectional.all(AppSpacing.xl),
        child: AppLoadingSkeleton(rows: 5),
      );
    }

    if ((state.status == SeekerJobSearchStatus.failure ||
            state.status == SeekerJobSearchStatus.offline) &&
        state.items.isEmpty) {
      return Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
        child: AppStateView(
          icon: state.status == SeekerJobSearchStatus.offline
              ? Icons.cloud_off_outlined
              : Icons.error_outline,
          title: l10n.seekerJobsLoadErrorTitle,
          body: jobErrorMessage(l10n, state.errorCode),
          actionLabel: l10n.retryButton,
          onAction: cubit.retry,
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 240) cubit.loadMore();
        return false;
      },
      child: RefreshIndicator(
        onRefresh: cubit.refresh,
        child: CustomScrollView(
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.xl,
                  AppSpacing.md,
                  AppSpacing.xl,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const UrgentHomeStrip(),
                    const SizedBox(height: AppSpacing.sm),
                    SeekerFilterSearchHeader(
                      activeCount: state.filters.activeCount,
                      onTap: onOpenFilters,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      height: AppSpacing.minTouchTarget,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: state.governorates.length + 1,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final governorate = index == 0
                              ? null
                              : state.governorates[index - 1];
                          final selected =
                              state.filters.governorateId == governorate?.id;
                          return ChoiceChip(
                            label: Text(
                              governorate?.localizedName(
                                    Localizations.localeOf(
                                      context,
                                    ).languageCode,
                                  ) ??
                                  l10n.seekerJobsAllGovernorates,
                            ),
                            selected: selected,
                            onSelected: (_) => cubit.applyFilters(
                              state.filters.copyWith(
                                governorateId: () => governorate?.id,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    if (!state.filters.isEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      ActiveJobFilters(
                        filters: state.filters,
                        governorates: state.governorates,
                        roles: state.roles,
                        onChanged: cubit.applyFilters,
                        onClearAll: cubit.clearFilters,
                      ),
                    ],
                    if (state.items.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        l10n.homeAvailableJobsCount(state.items.length),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (state.status == SeekerJobSearchStatus.refreshing)
              const SliverToBoxAdapter(child: LinearProgressIndicator()),
            if (state.items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
                  child: AppStateView(
                    icon: Icons.work_off_outlined,
                    title: l10n.seekerJobsEmptyTitle,
                    body: l10n.seekerJobsEmptyBody,
                    actionLabel: l10n.seekerJobsClearFilters,
                    onAction: cubit.clearFilters,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.xl,
                  AppSpacing.xs,
                  AppSpacing.xl,
                  AppSpacing.lg,
                ),
                sliver: SliverList.separated(
                  itemCount: state.items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final job = state.items[index];
                    return BlocBuilder<SavedJobsCubit, SavedJobsState>(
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
                        onTap: () => _openDetails(context, job.id),
                      ),
                    );
                  },
                ),
              ),
            if (state.status == SeekerJobSearchStatus.loadingMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
            if (state.filters.radiusKm != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.xl,
                    0,
                    AppSpacing.xl,
                    AppSpacing.xl,
                  ),
                  child: Text(
                    l10n.seekerJobsDistanceDisclosure,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openDetails(BuildContext context, String jobId) async {
    await context.push(AppRoutes.seekerJobDetailsLocation(jobId));
    if (!context.mounted) return;
    await Future.wait([
      context.read<SeekerJobSearchCubit>().refreshApplicationStatuses(),
      context.read<SavedJobsCubit>().load(),
    ]);
  }
}
