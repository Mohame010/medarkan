import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_breakpoints.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/jobs/presentation/cubit/saved_jobs_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_state.dart';
import 'package:medarkan/features/jobs/presentation/utils/job_l10n.dart';
import 'package:medarkan/features/jobs/presentation/widgets/job_filter_sheet.dart';
import 'package:medarkan/features/jobs/presentation/widgets/seeker_job_browse_body.dart';
import 'package:medarkan/features/jobs/presentation/widgets/seeker_location_sheet.dart';

class JobBrowseScreen extends StatefulWidget {
  const JobBrowseScreen({super.key});

  @override
  State<JobBrowseScreen> createState() => _JobBrowseScreenState();
}

class _JobBrowseScreenState extends State<JobBrowseScreen> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    context.read<SeekerJobSearchCubit>().load();
  }

  Future<void> _openFilters(SeekerJobSearchState state) async {
    final filters = await showJobFilterSheet(
      context,
      filters: state.filters,
      governorates: state.governorates,
      roles: state.roles,
    );
    if (filters != null && mounted) {
      context.read<SeekerJobSearchCubit>().applyFilters(filters);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<SavedJobsCubit, SavedJobsState>(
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
        child: ScreenWrapper(
          scrollable: false,
          maxWidth: AppBreakpoints.contentMaxWidth,
          padding: EdgeInsetsDirectional.zero,
          appBar: AppBar(
            title: Text(context.l10n.seekerJobsTitle),
            actions: [
              IconButton(
                tooltip: context.l10n.savedJobsTitle,
                onPressed: () => context.push(AppRoutes.savedJobs),
                icon: const Icon(Icons.bookmarks_outlined),
              ),
              BlocBuilder<SeekerJobSearchCubit, SeekerJobSearchState>(
                buildWhen: (previous, current) =>
                    previous.filters != current.filters ||
                    previous.governorates != current.governorates,
                builder: (context, state) => IconButton(
                  tooltip: context.l10n.seekerJobsFilterAction,
                  onPressed: () => _openFilters(state),
                  icon: Badge(
                    isLabelVisible: state.filters.activeCount > 0,
                    label: Text('${state.filters.activeCount}'),
                    child: const Icon(Icons.tune_rounded),
                  ),
                ),
              ),
            ],
          ),
          child: BlocConsumer<SeekerJobSearchCubit, SeekerJobSearchState>(
            listenWhen: (previous, current) =>
                previous.locationStatus != current.locationStatus ||
                previous.status != current.status ||
                previous.applicationStatusErrorCode !=
                    current.applicationStatusErrorCode,
            listener: (context, state) {
              if (state.locationStatus == SeekerLocationStatus.rationale) {
                unawaited(showSeekerLocationSheet(context));
              }
              if ((state.status == SeekerJobSearchStatus.failure ||
                      state.status == SeekerJobSearchStatus.offline) &&
                  state.items.isNotEmpty) {
                AppSnackBar.error(
                  context,
                  state.status == SeekerJobSearchStatus.offline
                      ? jobErrorMessage(context.l10n, state.errorCode)
                      : context.l10n.seekerJobsRefreshError,
                );
              }
              if (state.applicationStatusErrorCode != null) {
                AppSnackBar.error(
                  context,
                  context.l10n.applicationsStatusLoadError,
                );
              }
            },
            builder: (context, state) => SeekerJobBrowseBody(
              state: state,
              scrollController: _scrollController,
              onOpenFilters: () => _openFilters(state),
            ),
          ),
        ),
      );
}
