import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/jobs/domain/entities/job.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_details_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_details_state.dart';
import 'package:medarkan/features/jobs/presentation/utils/job_l10n.dart';
import 'package:medarkan/features/jobs/presentation/widgets/job_details_content.dart';

class JobDetailsScreen extends StatefulWidget {
  const JobDetailsScreen({super.key});

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<JobDetailsCubit>().load();
  }

  Future<void> _editJob(Job job) async {
    await context.push(AppRoutes.jobEditLocation(job.id));
    if (!mounted) return;
    context.read<JobDetailsCubit>().load(quiet: true);
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<JobDetailsCubit, JobDetailsState>(
        listener: (context, state) {
          if (state.errorCode != null) {
            AppSnackBar.error(
              context,
              jobErrorMessage(context.l10n, state.errorCode),
            );
          }
          if (state.actionSucceeded == 'closed') {
            AppSnackBar.success(context, context.l10n.jobClosedSuccess);
          } else if (state.actionSucceeded == 'reopened') {
            AppSnackBar.success(context, context.l10n.jobReopenedSuccess);
          }
        },
        builder: (context, state) {
          final job = state.job;
          return ScreenWrapper(
            scrollable: false,
            appBar: AppBar(
              title: Text(context.l10n.jobDetailsTitle),
              actions: [
                if (job != null && job.canEdit(DateTime.now()))
                  IconButton(
                    tooltip: context.l10n.jobEditAction,
                    onPressed: state.status == JobDetailsStatus.acting
                        ? null
                        : () => _editJob(job),
                    icon: const Icon(Icons.edit_outlined),
                  ),
              ],
            ),
            bottomNavigationBar: job == null
                ? null
                : _Actions(
                    job: job,
                    acting: state.status == JobDetailsStatus.acting,
                  ),
            child: switch (state.status) {
              JobDetailsStatus.initial ||
              JobDetailsStatus.loading => const AppLoadingSkeleton(rows: 6),
              JobDetailsStatus.failure ||
              JobDetailsStatus.offline when job == null => AppStateView(
                icon: state.status == JobDetailsStatus.offline
                    ? Icons.cloud_off_outlined
                    : Icons.error_outline,
                title: jobErrorMessage(context.l10n, state.errorCode),
                body: jobErrorMessage(context.l10n, state.errorCode),
                actionLabel: context.l10n.retryButton,
                onAction: context.read<JobDetailsCubit>().load,
              ),
              _ => RefreshIndicator(
                onRefresh: () =>
                    context.read<JobDetailsCubit>().load(quiet: true),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [JobDetailsContent(job: job!)],
                ),
              ),
            },
          );
        },
      );
}

class _Actions extends StatelessWidget {
  const _Actions({required this.job, required this.acting});
  final Job job;
  final bool acting;

  @override
  Widget build(BuildContext context) {
    final open = job.canEdit(DateTime.now());
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (open)
          SizedBox(
            width: double.infinity,
            height: AppSpacing.minTouchTarget,
            child: OutlinedButton(
              onPressed: acting ? null : () => _confirmClose(context),
              child: Text(context.l10n.jobCloseAction),
            ),
          )
        else
          AppButton(
            text: context.l10n.jobReopenAction,
            isLoading: acting,
            onPressed: () => _showReopen(context),
          ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          text: context.l10n.applicationsViewApplicants,
          onPressed: acting
              ? null
              : () => context.push(AppRoutes.ownerApplicationsLocation(job.id)),
        ),
      ],
    );
  }

  Future<void> _confirmClose(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.jobCloseConfirmTitle),
        content: Text(dialogContext.l10n.jobCloseConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.jobCancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.jobCloseAction),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<JobDetailsCubit>().closeJob();
    }
  }

  Future<void> _showReopen(BuildContext context) async {
    final days = await showDialog<int>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(dialogContext.l10n.jobReopenTitle),
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.xxl,
              0,
              AppSpacing.xxl,
              AppSpacing.md,
            ),
            child: Text(dialogContext.l10n.jobReopenBody),
          ),
          for (final duration in [7, 14, 30])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, duration),
              child: Text(dialogContext.l10n.jobDurationDays(duration)),
            ),
        ],
      ),
    );
    if (days != null && context.mounted) {
      context.read<JobDetailsCubit>().reopen(days);
    }
  }
}
