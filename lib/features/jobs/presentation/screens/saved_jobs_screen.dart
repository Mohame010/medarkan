import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/theme/app_breakpoints.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/jobs/presentation/cubit/saved_jobs_cubit.dart';
import 'package:medarkan/features/jobs/presentation/widgets/seeker_job_card.dart';

class SavedJobsScreen extends StatelessWidget {
  const SavedJobsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<SavedJobsCubit, SavedJobsState>(
        listenWhen: (previous, current) =>
            previous.errorCode != current.errorCode ||
            previous.applicationErrorCode != current.applicationErrorCode ||
            previous.lastChangedJobId != current.lastChangedJobId,
        listener: (context, state) {
          if (state.errorCode != null) {
            AppSnackBar.error(context, context.l10n.savedJobsError);
          } else if (state.applicationErrorCode != null) {
            AppSnackBar.error(
              context,
              context.l10n.applicationsStatusLoadError,
            );
          } else if (state.lastChangedJobId != null) {
            AppSnackBar.success(
              context,
              state.lastChangeSaved == true
                  ? context.l10n.savedJobsSavedSuccess
                  : context.l10n.savedJobsRemovedSuccess,
            );
          }
        },
        builder: (context, state) {
          final jobs = state.jobs.values.toList(growable: false);
          return ScreenWrapper(
            scrollable: false,
            maxWidth: AppBreakpoints.contentMaxWidth,
            padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
            appBar: AppBar(title: Text(context.l10n.savedJobsTitle)),
            child: switch (state.status) {
              SavedJobsStatus.initial ||
              SavedJobsStatus.loading => const AppLoadingSkeleton(rows: 5),
              SavedJobsStatus.failure when state.jobs.isEmpty => AppStateView(
                icon: Icons.bookmark_remove_outlined,
                title: context.l10n.savedJobsErrorTitle,
                body: context.l10n.savedJobsError,
                actionLabel: context.l10n.retryButton,
                onAction: context.read<SavedJobsCubit>().load,
              ),
              _ when state.jobs.isEmpty => AppStateView(
                icon: Icons.bookmarks_outlined,
                title: context.l10n.savedJobsEmptyTitle,
                body: context.l10n.savedJobsEmptyBody,
              ),
              _ => RefreshIndicator(
                onRefresh: context.read<SavedJobsCubit>().load,
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: jobs.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final job = jobs[index];
                    return SeekerJobCard(
                      key: ValueKey(job.id),
                      job: job,
                      application: state.applicationsByJob[job.id],
                      isSaved: true,
                      isSaving: state.actingJobId == job.id,
                      onToggleSaved: () =>
                          context.read<SavedJobsCubit>().toggle(job),
                      onTap: () async {
                        await context.push(
                          AppRoutes.seekerJobDetailsLocation(job.id),
                        );
                        if (context.mounted) {
                          await context.read<SavedJobsCubit>().load();
                        }
                      },
                    );
                  },
                ),
              ),
            },
          );
        },
      );
}
