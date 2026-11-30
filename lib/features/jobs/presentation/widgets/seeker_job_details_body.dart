import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/features/applications/presentation/widgets/application_quota_card.dart';
import 'package:medarkan/features/applications/presentation/widgets/my_application_card.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_details_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_details_state.dart';
import 'package:medarkan/features/jobs/presentation/utils/job_l10n.dart';
import 'package:medarkan/features/jobs/presentation/widgets/seeker_job_details_content.dart';

class SeekerJobDetailsBody extends StatelessWidget {
  const SeekerJobDetailsBody({required this.state, super.key});

  final SeekerJobDetailsState state;

  @override
  Widget build(BuildContext context) => switch (state.status) {
    SeekerJobDetailsStatus.initial ||
    SeekerJobDetailsStatus.loading => const AppLoadingSkeleton(rows: 5),
    SeekerJobDetailsStatus.notFound => AppStateView(
      icon: Icons.work_off_outlined,
      title: context.l10n.seekerJobUnavailableTitle,
      body: context.l10n.seekerJobUnavailableBody,
      actionLabel: context.l10n.seekerJobBackToList,
      onAction: context.pop,
    ),
    SeekerJobDetailsStatus.offline ||
    SeekerJobDetailsStatus.failure => AppStateView(
      icon: state.status == SeekerJobDetailsStatus.offline
          ? Icons.cloud_off_outlined
          : Icons.error_outline,
      title: context.l10n.seekerJobsLoadErrorTitle,
      body: jobErrorMessage(context.l10n, state.errorCode),
      actionLabel: context.l10n.retryButton,
      onAction: context.read<SeekerJobDetailsCubit>().load,
    ),
    SeekerJobDetailsStatus.loaded => RefreshIndicator(
      onRefresh: context.read<SeekerJobDetailsCubit>().load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xxl),
        children: [
          SeekerJobDetailsContent(job: state.job!),
          if (state.application != null) ...[
            Text(
              context.l10n.applicationsDetailsTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            MyApplicationCard(
              application: state.application!,
              acting: state.isWithdrawing,
              onWithdraw: context.read<SeekerJobDetailsCubit>().withdraw,
            ),
          ] else if (state.applicationLookupErrorCode != null)
            AppStateView(
              icon: Icons.assignment_late_outlined,
              title: context.l10n.applicationsStatusLoadError,
              body: context.l10n.applicationsStatusLoadError,
              actionLabel: context.l10n.retryButton,
              onAction: context.read<SeekerJobDetailsCubit>().load,
            )
          else
            ApplicationQuotaCard(
              entitlements: state.entitlements,
              errorCode: state.entitlementsErrorCode,
            ),
        ],
      ),
    ),
  };
}
