import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_owner_entities.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_owner_cubits.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_l10n.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_owner_memory_holder.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/legal_owner_proposal_card.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/legal_owner_request_actions.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/legal_owner_request_progress.dart';
import 'package:medarkan/features/legal_consultations/presentation/widgets/legal_owner_request_summary.dart';

class LegalOwnerRequestDetailsScreen extends StatefulWidget {
  const LegalOwnerRequestDetailsScreen({required this.holder, super.key});
  final LegalOwnerMemoryHolder holder;

  @override
  State<LegalOwnerRequestDetailsScreen> createState() =>
      _LegalOwnerRequestDetailsScreenState();
}

class _LegalOwnerRequestDetailsScreenState
    extends State<LegalOwnerRequestDetailsScreen> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients ||
        _scrollController.position.extentAfter > 320) {
      return;
    }
    context.read<LegalOwnerRequestDetailsCubit>().loadMoreProposals();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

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
          } else if (state.action == 'shortlisted') {
            AppSnackBar.success(
              context,
              context.l10n.legalOwnerShortlistSuccess,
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
            bottomNavigationBar:
                request == null ||
                    (request.status != 'open' && request.status != 'matched')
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
    final showProposals =
        request.status == 'open' || state.proposals.isNotEmpty;

    return RefreshIndicator(
      onRefresh: context.read<LegalOwnerRequestDetailsCubit>().load,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xxl,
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
                if (showProposals) ...[
                  const SizedBox(height: AppSpacing.xxxl),
                  LegalOwnerSectionTitle(
                    icon: Icons.people_alt_outlined,
                    title: context.l10n.legalOwnerProposals,
                    count: state.proposals.length,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    context.l10n.legalOwnerProposalsHelper,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
              ],
            ),
          ),
          if (showProposals && state.proposals.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.xl,
                ),
                child: LegalOwnerEmptyProposals(),
              ),
            ),
          if (showProposals && state.proposals.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.xl,
              ),
              sliver: SliverList.separated(
                itemCount: state.proposals.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  final proposal = state.proposals[index];
                  return LegalOwnerProposalCard(
                    key: ValueKey(proposal.id),
                    proposal: proposal,
                    onChoose: request.status == 'open' &&
                            (proposal.status == 'submitted' ||
                                proposal.status == 'shortlisted')
                        ? () => _confirmChoose(context, proposal)
                        : null,
                    onShortlist:
                        request.status == 'open' &&
                            proposal.status == 'submitted'
                        ? () => context
                              .read<LegalOwnerRequestDetailsCubit>()
                              .shortlist(proposal.id)
                        : null,
                  );
                },
              ),
            ),
          if (showProposals && state.loadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsetsDirectional.all(AppSpacing.xxl),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxxl)),
        ],
      ),
    );
  }

  Future<void> _confirmChoose(
    BuildContext context,
    LegalOwnerProposal proposal,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.legalOwnerChoose),
        content: Text(context.l10n.legalOwnerChooseWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.l10n.legalOwnerChoose),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<LegalOwnerRequestDetailsCubit>().choose(proposal.id);
    }
  }
}
