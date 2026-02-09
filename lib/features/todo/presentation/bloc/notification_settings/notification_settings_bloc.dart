import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/notification_settings.dart';
import '../../../domain/usecases/get_notification_settings.dart';
import '../../../domain/usecases/update_notification_settings.dart';
import '../../../../../core/usecases/usecase.dart';

part 'notification_settings_event.dart';
part 'notification_settings_state.dart';

class NotificationSettingsBloc
    extends Bloc<NotificationSettingsEvent, NotificationSettingsState> {
  final GetNotificationSettings _getNotificationSettings;
  final UpdateNotificationSettings _updateNotificationSettings;

  NotificationSettingsBloc({
    required GetNotificationSettings getNotificationSettings,
    required UpdateNotificationSettings updateNotificationSettings,
  }) : _getNotificationSettings = getNotificationSettings,
       _updateNotificationSettings = updateNotificationSettings,
       super(const NotificationSettingsState()) {
    on<NotificationSettingsRequested>(_onRequested);
    on<NotificationSettingsToggled>(_onToggled);
    on<NotificationReminderTimeChanged>(_onReminderTimeChanged);
    on<NotificationPermissionStatusChanged>(_onPermissionStatusChanged);
  }

  Future<void> _onRequested(
    NotificationSettingsRequested event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          status: NotificationSettingsStatus.loading,
          errorMessage: null,
        ),
      );
      final settings = await _getNotificationSettings(const NoParams());
      emit(
        state.copyWith(
          status: NotificationSettingsStatus.success,
          settings: settings,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: NotificationSettingsStatus.failure,
          errorMessage: 'Failed to load notification settings.',
        ),
      );
    }
  }

  Future<void> _onToggled(
    NotificationSettingsToggled event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    final currentSettings =
        state.settings ??
        const NotificationSettings(
          notificationsEnabled: false,
          reminderTime: ReminderTime(hour: 20, minute: 0),
        );

    final updatedSettings = currentSettings.copyWith(
      notificationsEnabled: event.enabled,
    );

    await _persistSettings(updatedSettings, emit);
  }

  Future<void> _onReminderTimeChanged(
    NotificationReminderTimeChanged event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    final currentSettings =
        state.settings ??
        const NotificationSettings(
          notificationsEnabled: false,
          reminderTime: ReminderTime(hour: 20, minute: 0),
        );

    final updatedSettings = currentSettings.copyWith(reminderTime: event.time);

    await _persistSettings(updatedSettings, emit);
  }

  void _onPermissionStatusChanged(
    NotificationPermissionStatusChanged event,
    Emitter<NotificationSettingsState> emit,
  ) {
    emit(state.copyWith(permissionDenied: event.permissionDenied));
  }

  Future<void> _persistSettings(
    NotificationSettings settings,
    Emitter<NotificationSettingsState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          status: NotificationSettingsStatus.loading,
          errorMessage: null,
        ),
      );
      await _updateNotificationSettings(
        UpdateNotificationSettingsParams(
          enabled: settings.notificationsEnabled,
          reminderTime: settings.reminderTime,
        ),
      );
      emit(
        state.copyWith(
          status: NotificationSettingsStatus.success,
          settings: settings,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: NotificationSettingsStatus.failure,
          errorMessage: 'Failed to update notification settings.',
        ),
      );
    }
  }
}
