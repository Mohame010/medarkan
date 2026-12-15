import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_breakpoints.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/applications/presentation/utils/application_l10n.dart';
import 'package:medarkan/features/applications/presentation/screens/apply_screen.dart';
import 'package:medarkan/features/applications/presentation/widgets/apply_dialog.dart';
import 'package:medarkan/features/jobs/presentation/cubit/saved_jobs_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_details_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_details_state.dart';
import 'package:medarkan/features/jobs/presentation/widgets/seeker_job_details_actions.dart';
import 'package:medarkan/features/jobs/presentation/widgets/seeker_job_details_body.dart';

class SeekerJobDetailsScreen extends StatefulWidget {
  const SeekerJobDetailsScreen({super.key});

  @override
  State<SeekerJobDetailsScreen> createState() => _SeekerJobDetailsScreenState();
}

class _SeekerJobDetailsScreenState extends State<SeekerJobDetailsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SeekerJobDetailsCubit>().load();
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<SavedJobsCubit, SavedJobsState>(
        listenWhen: (previous, current) =>
            previous.errorCode != current.errorCode ||
            previous.lastChangedJobId != current.lastChangedJobId,
        listener: _onSavedJobsState,
      ),
    ],
    child: BlocConsumer<SeekerJobDetailsCubit, SeekerJobDetailsState>(
      listenWhen: (previous, current) =>
          previous.actionErrorCode != current.actionErrorCode ||
          previous.applicationSubmitted != current.applicationSubmitted ||
          previous.applicationWithdrawn != current.applicationWithdrawn,
      listener: _onDetailsState,
      builder: (context, state) => ScreenWrapper(
        scrollable: false,
        maxWidth: AppBreakpoints.contentMaxWidth,
        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
        appBar: AppBar(
          title: Text(context.l10n.jobDetailsTitle),
          actions: [SeekerJobDetailsActions(job: state.job)],
        ),
        bottomNavigationBar: _buildApplyBar(context, state),
        child: SeekerJobDetailsBody(state: state),
      ),
    ),
  );

  Widget? _buildApplyBar(BuildContext context, SeekerJobDetailsState state) {
    final shouldShow =
        state.status == SeekerJobDetailsStatus.loaded &&
        state.application == null &&
        state.applicationLookupErrorCode == null;
    if (!shouldShow) return null;

    final entitlements = state.entitlements;
    final needsVerification =
        entitlements != null &&
        !entitlements.canApply &&
        entitlements.credentialKind == null;

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        AppSpacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (needsVerification) ...[
            _VerificationRequiredBanner(
              onStart: () => context.push(AppRoutes.verification),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          AppButton(
            text: context.l10n.applicationsApplyAction,
            isLoading: state.isApplying,
            onPressed: entitlements?.canApply != true
                ? null
                : () => _openApplyScreen(context),
          ),
        ],
      ),
    );
  }

  void _onSavedJobsState(BuildContext context, SavedJobsState state) {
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
  }

  void _onDetailsState(BuildContext context, SeekerJobDetailsState state) {
    if (state.actionErrorCode != null) {
      AppSnackBar.error(
        context,
        applicationErrorMessage(context.l10n, state.actionErrorCode),
      );
    } else if (state.applicationWithdrawn) {
      AppSnackBar.success(context, context.l10n.applicationsWithdrawSuccess);
    } else if (state.applicationSubmitted) {
      AppSnackBar.success(context, context.l10n.applicationsSubmittedAction);
    }
  }

  Future<void> _openApplyScreen(BuildContext context) async {
    final submission = await Navigator.of(context).push<ApplySubmission>(
      MaterialPageRoute(
        builder: (_) => ApplyScreen(
          questions:
              context.read<SeekerJobDetailsCubit>().state.job?.questions ??
              const [],
        ),
      ),
    );
    if (submission != null && context.mounted) {
      context.read<SeekerJobDetailsCubit>().apply(
        contactPhone: submission.phone,
        cvUrl: submission.cvUrl,
        answers: submission.answers,
      );
    }
  }
}

class _VerificationRequiredBanner extends StatelessWidget {
  const _VerificationRequiredBanner({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: scheme.tertiary.withAlpha(90)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_user_outlined, color: scheme.onTertiaryContainer),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.l10n.applicationsVerificationRequiredTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onTertiaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  context.l10n.applicationsVerificationRequiredBody,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onTertiaryContainer,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: onStart,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: Text(context.l10n.applicationsStartVerification),
                    style: TextButton.styleFrom(
                      foregroundColor: scheme.onTertiaryContainer,
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
