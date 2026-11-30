import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/notifications/domain/entities/notification_entities.dart';
import 'package:medarkan/features/notifications/domain/usecases/notification_preferences_use_case.dart';
import 'package:medarkan/features/notifications/presentation/cubit/notification_preferences_state.dart';

class NotificationPreferencesCubit extends Cubit<NotificationPreferencesState> {
  NotificationPreferencesCubit({
    required NotificationPreferencesUseCase preferences,
  }) : _preferences = preferences,
       super(const NotificationPreferencesState());

  final NotificationPreferencesUseCase _preferences;

  Future<void> load() async {
    emit(state.copyWith(status: NotificationPreferencesStatus.loading));
    final settings = await _preferences.load();
    final permission = await _preferences.permissionState();
    if (isClosed) return;
    if (settings.isSuccess && permission.isSuccess) {
      emit(
        state.copyWith(
          status: NotificationPreferencesStatus.loaded,
          preferences: settings.dataOrNull!,
          permission: permission.dataOrNull!,
          failureCode: () => null,
          isInitialized: true,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: NotificationPreferencesStatus.error,
          failureCode: () =>
              settings.failureOrNull?.code ??
              permission.failureOrNull?.code ??
              'unknown',
        ),
      );
    }
  }

  Future<bool> requestPermission() async {
    final result = await _preferences.requestPermission();
    if (isClosed) return false;
    final permission = result.dataOrNull;
    if (permission != null) emit(state.copyWith(permission: permission));
    return permission == NotificationPermissionState.allowed;
  }

  Future<void> openSettings() => _preferences.openSettings();

  Future<void> update(NotificationPreferences next) async {
    final previous = state.preferences;
    emit(
      state.copyWith(
        status: NotificationPreferencesStatus.saving,
        preferences: next,
      ),
    );
    final result = await _preferences.save(next);
    if (isClosed) return;
    if (result.isSuccess) {
      emit(
        state.copyWith(
          status: NotificationPreferencesStatus.loaded,
          failureCode: () => null,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: NotificationPreferencesStatus.error,
          preferences: previous,
          failureCode: () => result.failureOrNull?.code ?? 'unknown',
        ),
      );
    }
  }
}
