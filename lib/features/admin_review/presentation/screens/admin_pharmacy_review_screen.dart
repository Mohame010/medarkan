import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_decision.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_reason.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_queue_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_review_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_review_state.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_state.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_review_l10n.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_decision_prompts.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_pharmacy_ready_review.dart';

class AdminPharmacyReviewScreen extends StatefulWidget {
  const AdminPharmacyReviewScreen({super.key});

  @override
  State<AdminPharmacyReviewScreen> createState() =>
      _AdminPharmacyReviewScreenState();
}

class _AdminPharmacyReviewScreenState extends State<AdminPharmacyReviewScreen> {
  bool _decisionCompleted = false;

  Future<void> _returnToQueue({required bool refresh}) async {
    if (refresh) await context.read<AdminPharmacyQueueCubit>().refresh();
    if (!mounted) return;
    if (context.canPop()) {
      context.pop(_decisionCompleted);
    } else {
      context.go(AppRoutes.adminQueue);
    }
  }

  Future<void> _leave() async {
    await context.read<AdminPharmacyReviewCubit>().release();
    await _returnToQueue(refresh: !_decisionCompleted);
  }

  Future<void> _startDecision(AdminDecision decision) async {
    AdminReviewReason? reason;
    if (decision != AdminDecision.approve) {
      reason = await showAdminReasonSheet(
        context,
        AdminReviewKindDescriptor.pharmacy,
      );
      if (reason == null || !mounted) return;
    } else {
      final queue = context.read<AdminPharmacyQueueCubit>();
      final item = await queue.findItem(
        context.read<AdminPharmacyReviewCubit>().requestId,
      );
      if (!mounted) return;
      if (item != null &&
          (item.licenseAlreadyVerified || item.duplicateClaimsCount > 0)) {
        final proceed = await showPharmacyApprovalWarning(
          context,
          duplicateClaimsCount: item.duplicateClaimsCount,
          licenseAlreadyVerified: item.licenseAlreadyVerified,
        );
        if (proceed != true || !mounted) return;
      }
    }
    final confirmed = await showAdminDecisionConfirmation(
      context,
      decision,
      reason,
    );
    if (confirmed == true && mounted) {
      await context.read<AdminPharmacyReviewCubit>().decide(decision, reason);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop) _leave();
    },
    child: BlocConsumer<AdminPharmacyReviewCubit, AdminPharmacyReviewState>(
      listener: (context, state) async {
        if (state.phase == AdminReviewPhase.conflict) {
          AppSnackBar.error(
            context,
            adminErrorMessage(context.l10n, state.errorCode),
          );
          await _returnToQueue(refresh: true);
        } else if (state.errorCode == 'forbidden') {
          AppSnackBar.error(context, context.l10n.adminErrorForbidden);
          context.go(AppRoutes.adminMfa);
        } else if (state.phase == AdminReviewPhase.completed) {
          _decisionCompleted = true;
          AppSnackBar.success(
            context,
            context.l10n.adminPharmacyDecisionSuccess,
          );
          await _returnToQueue(refresh: true);
        } else if (state.errorCode != null &&
            state.phase == AdminReviewPhase.ready) {
          AppSnackBar.error(
            context,
            adminErrorMessage(context.l10n, state.errorCode),
          );
        }
      },
      builder: _body,
    ),
  );

  Widget _body(BuildContext context, AdminPharmacyReviewState state) {
    if (state.phase == AdminReviewPhase.loading ||
        state.phase == AdminReviewPhase.conflict ||
        state.phase == AdminReviewPhase.completed) {
      return const Scaffold(body: SafeArea(child: AppLoadingSkeleton(rows: 5)));
    }
    if (state.phase == AdminReviewPhase.expired) {
      return _StateScaffold(
        icon: Icons.timer_off_outlined,
        title: context.l10n.adminLeaseExpiredTitle,
        body: state.errorCode == null
            ? context.l10n.adminLeaseExpiredBody
            : adminErrorMessage(context.l10n, state.errorCode),
        onAction: () =>
            context.read<AdminPharmacyReviewCubit>().continueAfterExpiry(),
      );
    }
    if (state.phase == AdminReviewPhase.error || state.claim == null) {
      return _StateScaffold(
        icon: Icons.error_outline_rounded,
        title: context.l10n.adminGateErrorTitle,
        body: adminErrorMessage(context.l10n, state.errorCode),
        onAction: () => context.read<AdminPharmacyReviewCubit>().load(),
      );
    }
    return AdminPharmacyReadyReview(
      state: state,
      onLeave: _leave,
      onDecision: _startDecision,
    );
  }
}

class _StateScaffold extends StatelessWidget {
  const _StateScaffold({
    required this.icon,
    required this.title,
    required this.body,
    required this.onAction,
  });
  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.adminPharmacyReviewTitle)),
    body: SafeArea(
      child: AppStateView(
        icon: icon,
        title: title,
        body: body,
        actionLabel: context.l10n.retryButton,
        onAction: onAction,
      ),
    ),
  );
}
