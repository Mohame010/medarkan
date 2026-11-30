import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/jobs/domain/entities/seeker_job.dart';
import 'package:medarkan/features/jobs/presentation/cubit/saved_jobs_cubit.dart';

class SeekerJobDetailsActions extends StatelessWidget {
  const SeekerJobDetailsActions({required this.job, super.key});

  final SeekerJob? job;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      BlocBuilder<SavedJobsCubit, SavedJobsState>(
        buildWhen: (previous, current) {
          final jobId = job?.id;
          return jobId != null &&
              (previous.contains(jobId) != current.contains(jobId) ||
                  previous.actingJobId == jobId ||
                  current.actingJobId == jobId);
        },
        builder: (context, savedState) {
          final isSaved = job != null && savedState.contains(job!.id);
          return IconButton(
            tooltip: isSaved
                ? context.l10n.savedJobsRemoveAction
                : context.l10n.savedJobsSaveAction,
            onPressed: job == null || savedState.actingJobId == job!.id
                ? null
                : () => context.read<SavedJobsCubit>().toggle(job!),
            icon: savedState.actingJobId != null &&
                    savedState.actingJobId == job?.id
                ? const SizedBox.square(
                    dimension: AppSpacing.xl,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                  ),
          );
        },
      ),
      IconButton(
        tooltip: context.l10n.applicationsMyTitle,
        onPressed: () => context.push(AppRoutes.myApplications),
        icon: const Icon(Icons.assignment_outlined),
      ),
    ],
  );
}
