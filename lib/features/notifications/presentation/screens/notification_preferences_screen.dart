import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';
import 'package:medarkan/features/notifications/presentation/cubit/notification_preferences_cubit.dart';
import 'package:medarkan/features/notifications/presentation/cubit/notification_preferences_state.dart';
import 'package:medarkan/features/notifications/presentation/utils/notification_l10n.dart';

class NotificationPreferencesScreen extends StatelessWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ScreenWrapper(
      appBar: AppBar(title: Text(l10n.notificationPreferencesTitle)),
      child:
          BlocConsumer<
            NotificationPreferencesCubit,
            NotificationPreferencesState
          >(
            listenWhen: (previous, current) =>
                previous.status != current.status &&
                current.status == NotificationPreferencesStatus.error,
            listener: (context, state) => AppSnackBar.error(
              context,
              notificationErrorMessage(l10n, state.failureCode),
            ),
            builder: (context, state) {
              if (state.status == NotificationPreferencesStatus.loading) {
                return const AppLoadingSkeleton(rows: 4);
              }
              if (state.status == NotificationPreferencesStatus.error &&
                  !state.isInitialized) {
                return AppStateView(
                  icon: Icons.error_outline_rounded,
                  title: l10n.notificationsErrorTitle,
                  body: notificationErrorMessage(l10n, state.failureCode),
                  actionLabel: l10n.retryButton,
                  onAction: context.read<NotificationPreferencesCubit>().load,
                );
              }
              final cubit = context.read<NotificationPreferencesCubit>();
              final preferences = state.preferences;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.notificationPreferencesDescription,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsetsDirectional.zero,
                    title: Text(l10n.notificationPushMaster),
                    subtitle: Text(l10n.notificationPushMasterDescription),
                    value:
                        preferences.pushEnabled &&
                        state.permission == NotificationPermissionState.allowed,
                    onChanged:
                        state.status == NotificationPreferencesStatus.saving
                        ? null
                        : (enabled) => _changeMaster(
                            context,
                            cubit,
                            preferences,
                            enabled,
                          ),
                  ),
                  if (state.permission ==
                      NotificationPermissionState.denied) ...[
                    const SizedBox(height: AppSpacing.sm),
                    AppSectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(l10n.notificationPermissionDenied),
                          const SizedBox(height: AppSpacing.sm),
                          TextButton(
                            onPressed: cubit.openSettings,
                            child: Text(l10n.notificationOpenSettings),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const Divider(height: AppSpacing.xxxl),
                  _PreferenceSwitch(
                    title: l10n.notificationCategoryNewApplications,
                    value: preferences.newApplicationPush,
                    enabled:
                        preferences.pushEnabled &&
                        state.status != NotificationPreferencesStatus.saving,
                    onChanged: (value) => cubit.update(
                      preferences.copyWith(newApplicationPush: value),
                    ),
                  ),
                  _PreferenceSwitch(
                    title: l10n.notificationCategoryApplicationStatus,
                    value: preferences.applicationStatusPush,
                    enabled:
                        preferences.pushEnabled &&
                        state.status != NotificationPreferencesStatus.saving,
                    onChanged: (value) => cubit.update(
                      preferences.copyWith(applicationStatusPush: value),
                    ),
                  ),
                  _PreferenceSwitch(
                    title: l10n.notificationCategoryVerification,
                    value: preferences.verificationPush,
                    enabled:
                        preferences.pushEnabled &&
                        state.status != NotificationPreferencesStatus.saving,
                    onChanged: (value) => cubit.update(
                      preferences.copyWith(verificationPush: value),
                    ),
                  ),
                  _PreferenceSwitch(
                    title: l10n.urgentNotificationCategory,
                    value: preferences.urgentRequestsPush,
                    enabled:
                        preferences.pushEnabled &&
                        state.status != NotificationPreferencesStatus.saving,
                    onChanged: (value) => cubit.update(
                      preferences.copyWith(urgentRequestsPush: value),
                    ),
                  ),
                  _PreferenceSwitch(
                    title: l10n.notificationCategoryLegalRequests,
                    value: preferences.legalRequestsPush,
                    enabled:
                        preferences.pushEnabled &&
                        state.status != NotificationPreferencesStatus.saving,
                    onChanged: (value) => cubit.update(
                      preferences.copyWith(legalRequestsPush: value),
                    ),
                  ),
                  _PreferenceSwitch(
                    title: l10n.notificationCategoryLegalUpdates,
                    value: preferences.legalUpdatesPush,
                    enabled:
                        preferences.pushEnabled &&
                        state.status != NotificationPreferencesStatus.saving,
                    onChanged: (value) => cubit.update(
                      preferences.copyWith(legalUpdatesPush: value),
                    ),
                  ),
                ],
              );
            },
          ),
    );
  }

  Future<void> _changeMaster(
    BuildContext context,
    NotificationPreferencesCubit cubit,
    NotificationPreferences preferences,
    bool enabled,
  ) async {
    if (!enabled) {
      await cubit.update(preferences.copyWith(pushEnabled: false));
      return;
    }
    final l10n = context.l10n;
    final proceed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.notificationPermissionDialogTitle),
        content: Text(l10n.notificationPermissionDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.notificationPermissionContinue),
          ),
        ],
      ),
    );
    if (proceed != true || !context.mounted) return;
    final allowed = await cubit.requestPermission();
    if (!context.mounted) return;
    if (allowed) {
      await cubit.update(preferences.copyWith(pushEnabled: true));
    } else {
      AppSnackBar.error(context, l10n.notificationPermissionDenied);
    }
  }
}

class _PreferenceSwitch extends StatelessWidget {
  const _PreferenceSwitch({
    required this.title,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile.adaptive(
    contentPadding: EdgeInsetsDirectional.zero,
    title: Text(title),
    value: value,
    onChanged: enabled ? onChanged : null,
  );
}
