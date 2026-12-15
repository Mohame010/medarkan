import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/features/home/presentation/cubit/home_state.dart';
import 'package:medarkan/features/home/presentation/widgets/home_action_card.dart';
import 'package:medarkan/features/home/presentation/widgets/home_job_activity_sections.dart';
import 'package:medarkan/features/home/presentation/widgets/home_jobs_section.dart';
import 'package:medarkan/features/home/presentation/widgets/home_urgent_section.dart';
import 'package:medarkan/features/home/presentation/widgets/home_urgent_applicants_section.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_list_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_list_state.dart';
import 'package:medarkan/features/jobs/presentation/cubit/saved_jobs_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_cubit.dart';
import 'package:medarkan/features/jobs/presentation/utils/job_l10n.dart';
import 'package:medarkan/features/jobs/presentation/widgets/jobs_empty_state.dart';
import 'package:medarkan/features/jobs/presentation/widgets/owner_job_card.dart';
import 'package:medarkan/features/jobs/presentation/widgets/owner_job_filters.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/consultant_requests_tab.dart';

class HomeJobsTabView extends StatefulWidget {
  const HomeJobsTabView({required this.homeState, super.key});

  final HomeState homeState;

  @override
  State<HomeJobsTabView> createState() => _HomeJobsTabViewState();
}

class _HomeJobsTabViewState extends State<HomeJobsTabView> {
  int _urgentRefreshToken = 0;

  @override
  void initState() {
    super.initState();
    if (widget.homeState.isPharmacyOwner &&
        !widget.homeState.isLegalConsultant) {
      final cubit = context.read<JobListCubit>();
      if (cubit.state.status == JobListStatus.initial) {
        cubit.load();
      }
    }
  }

  @override
  void didUpdateWidget(HomeJobsTabView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wasShowingOwnerJobs =
        oldWidget.homeState.isPharmacyOwner &&
        !oldWidget.homeState.isLegalConsultant;
    final isShowingOwnerJobs =
        widget.homeState.isPharmacyOwner && !widget.homeState.isLegalConsultant;
    if (isShowingOwnerJobs && !wasShowingOwnerJobs) {
      final cubit = context.read<JobListCubit>();
      if (cubit.state.status == JobListStatus.initial) {
        cubit.load();
      }
    }
  }

  Future<void> _onRefresh() async {
    final futures = <Future<void>>[];
    if (widget.homeState.isPharmacyOwner) {
      futures.add(context.read<JobListCubit>().load(refresh: true));
    }
    if (widget.homeState.isPractitioner) {
      futures.add(context.read<SeekerJobSearchCubit>().refresh());
      futures.add(
        context.read<SavedJobsCubit>().load(includeApplicationStates: false),
      );
    }
    if (futures.isNotEmpty) {
      await Future.wait(futures);
    }
    if (mounted && widget.homeState.isPharmacyOwner) {
      setState(() => _urgentRefreshToken++);
    }
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (widget.homeState.isPharmacyOwner &&
        notification.metrics.extentAfter < 240) {
      context.read<JobListCubit>().loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.homeState.isLegalConsultant) {
      return const ConsultantRequestsTab();
    }
    final l10n = context.l10n;

    return BlocConsumer<JobListCubit, JobListState>(
      listenWhen: (previous, current) =>
          widget.homeState.isPharmacyOwner &&
          (current.status == JobListStatus.failure ||
              current.status == JobListStatus.offline) &&
          current.items.isNotEmpty &&
          previous.status != current.status,
      listener: (context, state) {
        AppSnackBar.error(
          context,
          jobErrorMessage(context.l10n, state.errorCode),
        );
      },
      builder: (context, jobState) {
        final showFilters =
            widget.homeState.isPharmacyOwner &&
            jobState.status != JobListStatus.initial &&
            !(jobState.status == JobListStatus.loading &&
                jobState.items.isEmpty) &&
            !(jobState.status == JobListStatus.failure &&
                jobState.items.isEmpty);

        return NotificationListener<ScrollNotification>(
          onNotification: _onScrollNotification,
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.xl,
                    AppSpacing.xl,
                    AppSpacing.xl,
                    0,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.homeState.isPractitioner) ...[
                          const HomeSavedJobsPreview(),
                          const HomeUrgentSection(
                            bottomSpacing: AppSpacing.xxl,
                          ),
                          const HomeJobsSection(showSavedJobsAction: false),
                        ],
                        if (widget.homeState.isPharmacyOwner) ...[
                          if (widget.homeState.isPractitioner)
                            const SizedBox(height: AppSpacing.xl),
                          HomeActionCard(
                            icon: Icons.add_business_rounded,
                            title: l10n.jobCreateTitle,
                            subtitle: l10n.jobPublishRoleDesc,
                            tone: AppTone.primary,
                            onTap: () async {
                              await context.push(AppRoutes.jobCreate);
                              if (context.mounted) {
                                context.read<JobListCubit>().load(
                                  refresh: true,
                                );
                              }
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                          HomeActionCard(
                            icon: Icons.bolt_outlined,
                            title: l10n.urgentOwnerTitle,
                            subtitle: l10n.urgentOwnerSubtitle,
                            tone: AppTone.warning,
                            onTap: () async {
                              await context.push(AppRoutes.urgentOwner);
                              if (mounted) {
                                setState(() => _urgentRefreshToken++);
                              }
                            },
                          ),
                          HomeUrgentApplicantsSection(
                            key: ValueKey(_urgentRefreshToken),
                          ),
                          if (showFilters) ...[
                            const SizedBox(height: AppSpacing.xxl),
                            OwnerJobFilters(state: jobState),
                            const SizedBox(height: AppSpacing.md),
                          ] else ...[
                            const SizedBox(height: AppSpacing.xxl),
                          ],
                        ],
                        if (!widget.homeState.isPractitioner &&
                            !widget.homeState.isPharmacyOwner) ...[
                          const HomeUrgentSection(bottomSpacing: AppSpacing.lg),
                          const HomeJobsSection(),
                        ],
                      ],
                    ),
                  ),
                ),
                if (widget.homeState.isPharmacyOwner)
                  _OwnerJobsSlivers(state: jobState),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppSpacing.huge),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OwnerJobsSlivers extends StatelessWidget {
  const _OwnerJobsSlivers({required this.state});

  final JobListState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<JobListCubit>();

    if (state.status == JobListStatus.initial ||
        (state.status == JobListStatus.loading && state.items.isEmpty)) {
      return const SliverPadding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.xl),
        sliver: SliverToBoxAdapter(child: AppLoadingSkeleton(rows: 4)),
      );
    }

    if ((state.status == JobListStatus.failure ||
            state.status == JobListStatus.offline) &&
        state.items.isEmpty) {
      return SliverPadding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.xl,
        ),
        sliver: SliverToBoxAdapter(
          child: AppStateView(
            icon: state.status == JobListStatus.offline
                ? Icons.cloud_off_outlined
                : Icons.error_outline,
            title: jobErrorMessage(l10n, state.errorCode),
            body: jobErrorMessage(l10n, state.errorCode),
            actionLabel: l10n.retryButton,
            onAction: cubit.load,
          ),
        ),
      );
    }

    if (state.items.isEmpty) {
      return SliverPadding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.xl,
        ),
        sliver: SliverToBoxAdapter(
          child: JobsEmptyState(pharmacies: state.pharmacies),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.xl),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverList.separated(
            itemCount: state.items.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final job = state.items[index];
              return OwnerJobCard(
                job: job,
                onTap: () async {
                  await context.push(AppRoutes.jobDetailsLocation(job.id));
                  if (context.mounted) {
                    cubit.load(refresh: true);
                  }
                },
              );
            },
          ),
          if (state.status == JobListStatus.loadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }
}
