import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/di/injection_container.dart';
import 'package:medarkan/core/notifications/notification_tap_coordinator.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/notifications/presentation/cubit/notification_inbox_cubit.dart';
import 'package:medarkan/features/notifications/presentation/cubit/notification_inbox_state.dart';
import 'package:medarkan/features/notifications/presentation/cubit/unread_notifications_cubit.dart';
import 'package:medarkan/features/notifications/presentation/utils/notification_l10n.dart';
import 'package:medarkan/features/notifications/presentation/widgets/notification_card.dart';

class NotificationInboxScreen extends StatefulWidget {
  const NotificationInboxScreen({super.key});

  @override
  State<NotificationInboxScreen> createState() =>
      _NotificationInboxScreenState();
}

class _NotificationInboxScreenState extends State<NotificationInboxScreen> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    if (sl.isRegistered<NotificationTapCoordinator>()) {
      sl<NotificationTapCoordinator>().setInboxActive(true);
    }
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < 240) {
      context.read<NotificationInboxCubit>().loadMore();
    }
  }

  @override
  void dispose() {
    if (sl.isRegistered<NotificationTapCoordinator>()) {
      sl<NotificationTapCoordinator>().setInboxActive(false);
    }
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ScreenWrapper(
      scrollable: false,
      padding: EdgeInsetsDirectional.zero,
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: [
          IconButton(
            tooltip: l10n.notificationsMarkAllRead,
            onPressed: () =>
                context.read<NotificationInboxCubit>().markAllRead(),
            icon: const Icon(Icons.done_all_rounded),
          ),
          IconButton(
            tooltip: l10n.notificationPreferencesTitle,
            onPressed: () => context.push(AppRoutes.notificationPreferences),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      child: BlocBuilder<NotificationInboxCubit, NotificationInboxState>(
        builder: (context, state) {
          if (state.status == NotificationInboxStatus.loading) {
            return const AppLoadingSkeleton(rows: 5);
          }
          if (state.status == NotificationInboxStatus.error &&
              state.items.isEmpty) {
            return AppStateView(
              icon: state.failureCode == 'offline'
                  ? Icons.cloud_off_rounded
                  : Icons.error_outline_rounded,
              title: state.failureCode == 'offline'
                  ? l10n.notificationsOfflineTitle
                  : l10n.notificationsErrorTitle,
              body: notificationErrorMessage(l10n, state.failureCode),
              actionLabel: l10n.retryButton,
              onAction: context.read<NotificationInboxCubit>().load,
            );
          }
          if (state.items.isEmpty) {
            return AppStateView(
              icon: Icons.notifications_none_rounded,
              title: l10n.notificationsEmptyTitle,
              body: l10n.notificationsEmptyBody,
              actionLabel: l10n.retryButton,
              onAction: context.read<NotificationInboxCubit>().refresh,
            );
          }
          return RefreshIndicator(
            onRefresh: context.read<NotificationInboxCubit>().refresh,
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
              itemCount:
                  state.items.length +
                  (state.isLoadingMore || state.failureCode != null ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == state.items.length) {
                  return Padding(
                    padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                    child: state.isLoadingMore
                        ? const Center(child: CircularProgressIndicator())
                        : Column(
                            children: [
                              Text(
                                notificationErrorMessage(
                                  l10n,
                                  state.failureCode,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              TextButton(
                                onPressed: context
                                    .read<NotificationInboxCubit>()
                                    .loadMore,
                                child: Text(l10n.retryButton),
                              ),
                            ],
                          ),
                  );
                }
                final item = state.items[index];
                return Padding(
                  padding: const EdgeInsetsDirectional.only(
                    bottom: AppSpacing.md,
                  ),
                  child: NotificationCard(
                    key: ValueKey(item.id),
                    notification: item,
                    onTap: () {
                      context.read<NotificationInboxCubit>().markRead(item.id);
                      context.read<UnreadNotificationsCubit>().refresh();
                      final coordinator =
                          sl.isRegistered<NotificationTapCoordinator>()
                          ? sl<NotificationTapCoordinator>()
                          : null;
                      final payload = {
                        'notification_id': item.id,
                        'event_type': item.eventType,
                        'entity_id': item.entityId,
                        ...item.data,
                      };
                      final destination = coordinator?.resolveDestination(
                        payload,
                      );
                      final isVerificationStatus =
                          (item.eventType ==
                              'practitioner_verification_decided' ||
                          item.eventType == 'consultant_verification_decided');
                      if (isVerificationStatus) {
                        NotificationTapCoordinator
                            .verificationStatusChangedTick
                            .value++;
                      }
                      if (destination != null && context.mounted) {
                        if (destination == AppRoutes.home) {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(destination);
                          }
                        } else {
                          context.push(destination);
                        }
                      }
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
