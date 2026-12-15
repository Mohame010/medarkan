import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_owner_cubits.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_l10n.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_owner_memory_holder.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/legal_owner_proposal_card.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/legal_owner_request_actions.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/legal_owner_request_progress.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/legal_owner_request_summary.dart';

class LegalOwnerRequestDetailsScreen extends StatelessWidget {
  const LegalOwnerRequestDetailsScreen({required this.holder, super.key});
  final LegalOwnerMemoryHolder holder;

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<
        LegalOwnerRequestDetailsCubit,
        LegalOwnerRequestDetailsState
      >(
        listenWhen: (previous, current) =>
            previous.errorCode != current.errorCode ||
            previous.action != current.action,
        listener: (context, state) {
          if (state.errorCode != null) {
            AppSnackBar.error(
              context,
              legalConsultationError(context.l10n, state.errorCode),
            );
          } else if (state.action == 'reviewed') {
            AppSnackBar.success(
              context,
              context.l10n.legalOwnerReviewSubmitted,
            );
          } else if (state.action == 'cancelled') {
            AppSnackBar.success(
              context,
              context.l10n.legalOwnerStatusCancelled,
            );
          }
        },
        builder: (context, state) {
          final request = state.request;
          return ScreenWrapper(
            scrollable: false,
            maxWidth: 560,
            padding: EdgeInsetsDirectional.zero,
            appBar: AppBar(
              title: Text(context.l10n.legalRequestDetailsTitle),
              actions: [
                IconButton(
                  tooltip: context.l10n.legalOwnerRefresh,
                  onPressed: state.status == LegalOwnerLoad.loading
                      ? null
                      : context.read<LegalOwnerRequestDetailsCubit>().load,
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            bottomNavigationBar: request == null || request.status != 'open'
                ? null
                : LegalOwnerRequestBottomAction(request: request),
            child: _body(context, state),
          );
        },
      );

  Widget _body(BuildContext context, LegalOwnerRequestDetailsState state) {
    if (state.status == LegalOwnerLoad.loading && state.request == null) {
      return const SingleChildScrollView(child: AppLoadingSkeleton(rows: 5));
    }
    if (state.status == LegalOwnerLoad.failure && state.request == null) {
      return AppStateView(
        icon: Icons.error_outline_rounded,
        title: context.l10n.notificationsErrorTitle,
        body: legalConsultationError(context.l10n, state.errorCode),
        actionLabel: context.l10n.retryButton,
        onAction: context.read<LegalOwnerRequestDetailsCubit>().load,
      );
    }
    final request = state.request;
    if (request == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: context.read<LegalOwnerRequestDetailsCubit>().load,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xxxl,
            ),
            sliver: SliverList.list(
              children: [
                LegalOwnerRequestSummary(request: request),
                const SizedBox(height: AppSpacing.xxl),
                LegalOwnerSectionTitle(
                  icon: Icons.route_outlined,
                  title: context.l10n.legalOwnerTrackingTitle,
                ),
                const SizedBox(height: AppSpacing.md),
                LegalOwnerRequestProgress(status: request.status),
                if (request.status == 'completed') ...[
                  const SizedBox(height: AppSpacing.xxl),
                  LegalOwnerReviewForm(
                    cubit: context.read<LegalOwnerRequestDetailsCubit>(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
