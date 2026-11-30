import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_queue_item.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_queue_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_queue_state.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_relative_time.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_warning_chip.dart';

class AdminPractitionerQueueView extends StatelessWidget {
  const AdminPractitionerQueueView({this.cubit, super.key});

  final AdminQueueCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final activeCubit = cubit ?? context.read<AdminQueueCubit>();
    return BlocBuilder<AdminQueueCubit, AdminQueueState>(
        bloc: activeCubit,
        builder: (context, state) {
          final l10n = context.l10n;
          if (state.phase == AdminQueuePhase.loading) {
            return const AppLoadingSkeleton(rows: 5);
          }
          if (state.phase == AdminQueuePhase.error) {
            return _QueueState(
              icon: Icons.error_outline_rounded,
              title: l10n.adminGateErrorTitle,
              body: l10n.adminQueueLoadError,
              onRefresh: activeCubit.refresh,
              onAction: activeCubit.load,
            );
          }
          if (state.items.isEmpty) {
            return _QueueState(
              icon: Icons.inbox_outlined,
              title: l10n.adminQueueEmptyTitle,
              body: l10n.adminQueueEmptyBody,
              onRefresh: activeCubit.refresh,
              onAction: activeCubit.load,
            );
          }
          return RefreshIndicator(
            onRefresh: activeCubit.refresh,
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification.metrics.pixels >=
                    notification.metrics.maxScrollExtent - 200) {
                  activeCubit.loadMore();
                }
                return false;
              },
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: AppSpacing.md,
                ),
                itemCount: state.items.length + (state.hasMore ? 1 : 0),
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) => index == state.items.length
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                        child: Center(
                          child: CircularProgressIndicator.adaptive(),
                        ),
                      )
                    : _QueueItemCard(item: state.items[index]),
              ),
            ),
          );
        },
      );
  }
}

class _QueueItemCard extends StatelessWidget {
  const _QueueItemCard({required this.item});
  final AdminQueueItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final kind = switch (item.kind) {
      'pharmacist' => l10n.adminKindPharmacist,
      'legal_consultant' => l10n.adminKindLegalConsultant,
      _ => l10n.adminKindIntern,
    };
    return Card(
      elevation: 0,
      child: ListTile(
        minTileHeight: 64,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        onTap: () => context.push(
          item.kind == 'legal_consultant'
              ? AppRoutes.adminConsultantReviewLocation(item.requestId)
              : AppRoutes.adminReviewLocation(item.requestId),
        ),
        title: Text(item.submittedFullName, style: theme.textTheme.titleMedium),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.adminQueueSecondary(
                kind,
                adminRelativeTime(l10n, item.submittedAt),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
            if (item.claimedByOther ||
                item.duplicateClaimsCount > 0 ||
                item.numberAlreadyVerified) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  if (item.claimedByOther)
                    AdminWarningChip(
                      icon: Icons.lock_clock_outlined,
                      label: l10n.adminClaimedByOther,
                    ),
                  if (item.duplicateClaimsCount > 0)
                    AdminWarningChip(
                      icon: Icons.content_copy_outlined,
                      label: l10n.adminDuplicateClaims,
                    ),
                  if (item.numberAlreadyVerified)
                    AdminWarningChip(
                      icon: Icons.verified_user_outlined,
                      label: l10n.adminNumberAlreadyVerified,
                      strong: true,
                    ),
                ],
              ),
            ],
          ],
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

class _QueueState extends StatelessWidget {
  const _QueueState({
    required this.icon,
    required this.title,
    required this.body,
    required this.onRefresh,
    required this.onAction,
  });
  final IconData icon;
  final String title;
  final String body;
  final Future<void> Function() onRefresh;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh,
    child: SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: AppStateView(
          icon: icon,
          title: title,
          body: body,
          actionLabel: context.l10n.retryButton,
          onAction: onAction,
        ),
      ),
    ),
  );
}
