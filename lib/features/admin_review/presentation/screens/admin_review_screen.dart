import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_decision.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_evidence_slot.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_reason.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_state.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_review_l10n.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_decision_bar.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_decision_prompts.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_evidence_section.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_request_details_card.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_review_checklist.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_lease_banner.dart';

class AdminReviewScreen extends StatefulWidget {
  const AdminReviewScreen({super.key});

  @override
  State<AdminReviewScreen> createState() => _AdminReviewScreenState();
}

class _AdminReviewScreenState extends State<AdminReviewScreen> {
  Future<void> _leave() async {
    await context.read<AdminReviewCubit>().release();
    if (mounted) context.go(AppRoutes.adminQueue);
  }

  Future<void> _startDecision(AdminDecision decision) async {
    final cubit = context.read<AdminReviewCubit>();
    AdminReviewReason? reason;
    if (decision != AdminDecision.approve) {
      reason = await showAdminReasonSheet(
        context,
        cubit.kind == AdminReviewKind.consultant
            ? AdminReviewKindDescriptor.consultant
            : AdminReviewKindDescriptor.practitioner,
      );
      if (reason == null || !mounted) return;
    }
    final confirmed = await showAdminDecisionConfirmation(
      context,
      decision,
      reason,
    );
    if (confirmed == true && mounted) {
      await context.read<AdminReviewCubit>().decide(decision, reason);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leave();
      },
      child: BlocConsumer<AdminReviewCubit, AdminReviewState>(
        listener: (context, state) {
          if (state.phase == AdminReviewPhase.conflict) {
            AppSnackBar.error(
              context,
              adminErrorMessage(context.l10n, state.errorCode),
            );
            context.go(AppRoutes.adminQueue);
            return;
          }
          if (state.errorCode == 'forbidden') {
            AppSnackBar.error(context, context.l10n.adminErrorForbidden);
            context.go(AppRoutes.adminMfa);
            return;
          }
          if (state.phase == AdminReviewPhase.completed) {
            AppSnackBar.success(context, context.l10n.adminDecisionSuccess);
            context.go(AppRoutes.adminQueue);
            return;
          }
          if (state.errorCode != null &&
              state.phase == AdminReviewPhase.ready) {
            AppSnackBar.error(
              context,
              adminErrorMessage(context.l10n, state.errorCode),
            );
          }
        },
        builder: (context, state) => _body(context, state),
      ),
    );
  }

  Widget _body(BuildContext context, AdminReviewState state) {
    if (state.phase == AdminReviewPhase.loading ||
        state.phase == AdminReviewPhase.conflict ||
        state.phase == AdminReviewPhase.completed) {
      return const Scaffold(body: SafeArea(child: AppLoadingSkeleton(rows: 5)));
    }
    if (state.phase == AdminReviewPhase.expired) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.adminReviewTitle)),
        body: SafeArea(
          child: AppStateView(
            icon: Icons.timer_off_outlined,
            title: context.l10n.adminLeaseExpiredTitle,
            body: state.errorCode == null
                ? context.l10n.adminLeaseExpiredBody
                : adminErrorMessage(context.l10n, state.errorCode),
            actionLabel: context.l10n.adminLeaseContinue,
            onAction: () =>
                context.read<AdminReviewCubit>().continueAfterExpiry(),
          ),
        ),
      );
    }
    if (state.phase == AdminReviewPhase.error || state.claim == null) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.adminReviewTitle)),
        body: SafeArea(
          child: AppStateView(
            icon: Icons.error_outline_rounded,
            title: context.l10n.adminGateErrorTitle,
            body: adminErrorMessage(context.l10n, state.errorCode),
            actionLabel: context.l10n.retryButton,
            onAction: () => context.read<AdminReviewCubit>().load(),
          ),
        ),
      );
    }
    final cubit = context.read<AdminReviewCubit>();
    final claim = state.claim!;
    return ScreenWrapper(
      appBar: AppBar(
        title: Text(context.l10n.adminReviewTitle),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: _leave,
          icon: const BackButtonIcon(),
        ),
      ),
      padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
      maxWidth: 560.0,
      bottomNavigationBar: AdminDecisionBar(
        canApprove: state.allChecked,
        isSubmitting: state.isSubmitting,
        onApprove: () => _startDecision(AdminDecision.approve),
        onResubmit: () => _startDecision(AdminDecision.needsResubmission),
        onReject: () => _startDecision(AdminDecision.reject),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminLeaseBanner(remaining: state.remaining),
          const SizedBox(height: AppSpacing.xxl),
          AdminRequestDetailsCard(claim: claim, branch: state.branch),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            context.l10n.adminEvidenceTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          for (final slot in state.evidenceStatus.keys) ...[
            AdminEvidenceSection(
              slot: slot,
              status: state.evidenceStatus[slot]!,
              holder: cubit.evidence,
              challengeCode: slot == AdminEvidenceSlot.selfie ||
                      slot == AdminEvidenceSlot.proof
                  ? claim.challengeCode
                  : null,
              onRetry: () => cubit.loadEvidence(slot),
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
          AdminReviewChecklist(
            values: state.checks,
            onChanged: cubit.setCheck,
            descriptor: cubit.kind == AdminReviewKind.consultant
                ? AdminReviewKindDescriptor.consultant
                : AdminReviewKindDescriptor.practitioner,
          ),
          const SizedBox(height: AppSpacing.huge),
        ],
      ),
    );
  }
}
