import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_consultant_entities.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_consultant_cubits.dart';

class LegalProposalsScreen extends StatelessWidget {
  const LegalProposalsScreen({super.key});

  @override
  Widget build(BuildContext context) => ScreenWrapper(
    scrollable: false,
    padding: EdgeInsetsDirectional.zero,
    appBar: AppBar(title: Text(context.l10n.legalMyProposalsTitle)),
    child: const LegalProposalsContent(),
  );
}

class LegalProposalsContent extends StatelessWidget {
  const LegalProposalsContent({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<LegalProposalListCubit, LegalProposalListState>(
        builder: (context, state) {
          if (state.status == LegalLoadStatus.loading && state.items.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: AppLoadingSkeleton(rows: 6),
            );
          }
          if (state.status == LegalLoadStatus.failure && state.items.isEmpty) {
            return AppStateView(
              icon: Icons.error_outline,
              title: context.l10n.notificationsErrorTitle,
              body: context.l10n.unexpectedError,
              actionLabel: context.l10n.retryButton,
              onAction: context.read<LegalProposalListCubit>().load,
            );
          }
          if (state.items.isEmpty) {
            return AppStateView(
              icon: Icons.description_outlined,
              title: context.l10n.legalProposalsEmpty,
              body: context.l10n.legalProposalsEmptyBody,
              actionLabel: context.l10n.legalRequestsTitle,
              onAction: () => context.go(AppRoutes.legalRequests),
            );
          }
          return RefreshIndicator(
            onRefresh: context.read<LegalProposalListCubit>().load,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
              itemCount: state.items.length + (state.hasMore ? 1 : 0),
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                if (index == state.items.length) {
                  return Center(
                    child: TextButton(
                      onPressed: state.loadingMore
                          ? null
                          : context.read<LegalProposalListCubit>().loadMore,
                      child: state.loadingMore
                          ? const CircularProgressIndicator()
                          : Text(context.l10n.legalLoadMore),
                    ),
                  );
                }
                return _ProposalCard(
                  item: state.items[index],
                  onWithdraw: () => context
                      .read<LegalProposalListCubit>()
                      .withdraw(state.items[index].id),
                );
              },
            ),
          );
        },
      );
}

class _ProposalCard extends StatelessWidget {
  const _ProposalCard({required this.item, required this.onWithdraw});

  final LegalProposal item;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final submittedAt = DateTime.tryParse(item.createdAtRaw)?.toLocal();
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        onTap: item.status == 'chosen'
            ? () => context.push(AppRoutes.legalMatchLocation(item.requestId))
            : null,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                item.requestTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _ProposalStatus(status: item.status),
              ),
              if (submittedAt != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  DateFormat.yMMMd(
                    Localizations.localeOf(context).languageCode,
                  ).add_jm().format(submittedAt),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Text(
                item.message,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
              if (item.status == 'submitted') ...[
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: onWithdraw,
                    icon: const Icon(Icons.undo_rounded),
                    label: Text(context.l10n.legalWithdraw),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ProposalStatus extends StatelessWidget {
  const _ProposalStatus({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, icon) = switch (status) {
      'submitted' => (context.l10n.legalStatusSubmitted, Icons.schedule),
      'shortlisted' => (
        context.l10n.legalStatusShortlisted,
        Icons.star_outline_rounded,
      ),
      'chosen' => (
        context.l10n.legalStatusChosen,
        Icons.check_circle_outline_rounded,
      ),
      'rejected' => (context.l10n.legalStatusRejected, Icons.cancel_outlined),
      'withdrawn' => (context.l10n.legalStatusWithdrawn, Icons.undo_rounded),
      'declined' => (context.l10n.legalStatusDeclined, Icons.block_outlined),
      _ => (status, Icons.info_outline_rounded),
    };
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}
