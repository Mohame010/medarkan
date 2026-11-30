import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/applications/domain/entities/application_entities.dart';
import 'package:medarkan/features/applications/presentation/cubit/my_applications_cubit.dart';
import 'package:medarkan/features/applications/presentation/cubit/owner_applications_feed_cubit.dart';
import 'package:medarkan/features/applications/presentation/utils/application_l10n.dart';
import 'package:medarkan/features/applications/presentation/widgets/owner_application_feed_card.dart';

class OwnerApplicationsFeedScreen extends StatelessWidget {
  const OwnerApplicationsFeedScreen({super.key});

  @override
  Widget build(BuildContext context) => ScreenWrapper(
    scrollable: false,
    appBar: AppBar(title: Text(context.l10n.applicationsOwnerTitle)),
    child: BlocBuilder<OwnerApplicationsFeedCubit, OwnerApplicationsFeedState>(
      builder: (context, state) {
        final cubit = context.read<OwnerApplicationsFeedCubit>();
        if (state.status == ApplicationsListStatus.loading &&
            state.items.isEmpty) {
          return const AppLoadingSkeleton(rows: 5);
        }
        if ((state.status == ApplicationsListStatus.failure ||
                state.status == ApplicationsListStatus.offline) &&
            state.items.isEmpty) {
          return AppStateView(
            icon: state.status == ApplicationsListStatus.offline
                ? Icons.cloud_off_outlined
                : Icons.error_outline,
            title: applicationErrorMessage(context.l10n, state.errorCode),
            body: applicationErrorMessage(context.l10n, state.errorCode),
            actionLabel: context.l10n.retryButton,
            onAction: cubit.load,
          );
        }
        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < 240) cubit.loadMore();
            return false;
          },
          child: RefreshIndicator(
            onRefresh: cubit.load,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: SegmentedButton<OwnerApplicationsSort>(
                    segments: [
                      ButtonSegment(
                        value: OwnerApplicationsSort.newest,
                        label: Text(context.l10n.applicationsSortNewest),
                      ),
                      ButtonSegment(
                        value: OwnerApplicationsSort.oldest,
                        label: Text(context.l10n.applicationsSortOldest),
                      ),
                    ],
                    selected: {state.sort},
                    onSelectionChanged: (value) => cubit.setSort(value.first),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppSpacing.md),
                ),
                if (state.items.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppStateView(
                      icon: Icons.people_outline,
                      title: context.l10n.applicationsOwnerEmptyTitle,
                      body: context.l10n.applicationsOwnerEmptyBody,
                    ),
                  )
                else
                  SliverList.separated(
                    itemCount: state.items.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final item = state.items[index];
                      return OwnerApplicationFeedCard(
                        key: ValueKey(item.id),
                        application: item,
                        onTap: item.jobId.isEmpty
                            ? null
                            : () => context.push(
                                AppRoutes.ownerApplicationsLocation(item.jobId),
                              ),
                      );
                    },
                  ),
                if (state.status == ApplicationsListStatus.loadingMore)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
