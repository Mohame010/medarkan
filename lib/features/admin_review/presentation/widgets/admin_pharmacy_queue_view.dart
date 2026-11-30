import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_pharmacy_queue_item.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_queue_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_queue_state.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_relative_time.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_review_l10n.dart';
import 'package:medarkan/features/admin_review/presentation/widgets/admin_warning_chip.dart';

class AdminPharmacyQueueView extends StatelessWidget {
  const AdminPharmacyQueueView({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AdminPharmacyQueueCubit, AdminPharmacyQueueState>(
        builder: (context, state) {
          if (state.phase == AdminPharmacyQueuePhase.initial ||
              state.phase == AdminPharmacyQueuePhase.loading) {
            return const AppLoadingSkeleton(rows: 5);
          }
          if (state.phase == AdminPharmacyQueuePhase.error) {
            return _RefreshState(
              icon: Icons.error_outline_rounded,
              title: context.l10n.adminGateErrorTitle,
              body: state.errorCode == 'network'
                  ? context.l10n.adminMfaOffline
                  : context.l10n.adminPharmacyQueueLoadError,
              onRefresh: context.read<AdminPharmacyQueueCubit>().refresh,
            );
          }
          if (state.items.isEmpty) {
            return _RefreshState(
              icon: Icons.local_pharmacy_outlined,
              title: context.l10n.adminPharmacyQueueEmptyTitle,
              body: context.l10n.adminPharmacyQueueEmptyBody,
              onRefresh: context.read<AdminPharmacyQueueCubit>().refresh,
            );
          }
          return RefreshIndicator(
            onRefresh: context.read<AdminPharmacyQueueCubit>().refresh,
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification.metrics.pixels >=
                    notification.metrics.maxScrollExtent - 200) {
                  context.read<AdminPharmacyQueueCubit>().loadMore();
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
                itemBuilder: (context, index) {
                  if (index < state.items.length) {
                    return _PharmacyQueueCard(item: state.items[index]);
                  }
                  if (state.errorCode != null) {
                    return Column(
                      children: [
                        Text(
                          context.l10n.adminQueueLoadMoreError,
                          textAlign: TextAlign.center,
                        ),
                        TextButton(
                          onPressed: context
                              .read<AdminPharmacyQueueCubit>()
                              .loadMore,
                          child: Text(context.l10n.retryButton),
                        ),
                      ],
                    );
                  }
                  return const Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Center(child: CircularProgressIndicator.adaptive()),
                  );
                },
              ),
            ),
          );
        },
      );
}

class _PharmacyQueueCard extends StatelessWidget {
  const _PharmacyQueueCard({required this.item});
  final AdminPharmacyQueueItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      elevation: 0,
      child: ListTile(
        minTileHeight: 64,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        onTap: () =>
            context.push(AppRoutes.adminPharmacyReviewLocation(item.requestId)),
        title: Text(item.pharmacyName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.adminPharmacyQueueSecondary(
                adminPharmacyRelationLabel(l10n, item.applicantRelation),
                adminRelativeTime(l10n, item.submittedAt),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (item.claimedByOther ||
                item.duplicateClaimsCount > 0 ||
                item.licenseAlreadyVerified) ...[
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
                      label: l10n.adminPharmacyDuplicateClaims(
                        item.duplicateClaimsCount,
                      ),
                    ),
                  if (item.licenseAlreadyVerified)
                    AdminWarningChip(
                      icon: Icons.verified_user_outlined,
                      label: l10n.adminPharmacyLicenseAlreadyVerified,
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

class _RefreshState extends StatelessWidget {
  const _RefreshState({
    required this.icon,
    required this.title,
    required this.body,
    required this.onRefresh,
  });
  final IconData icon;
  final String title;
  final String body;
  final Future<void> Function() onRefresh;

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
          onAction: onRefresh,
        ),
      ),
    ),
  );
}
