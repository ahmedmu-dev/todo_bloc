part of 'notification_settings_bloc.dart';

abstract class NotificationSettingsEvent extends Equatable {
  const NotificationSettingsEvent();

  @override
  List<Object?> get props => [];
}

class NotificationSettingsRequested extends NotificationSettingsEvent {
  const NotificationSettingsRequested();
}

class NotificationSettingsToggled extends NotificationSettingsEvent {
  final bool enabled;

  const NotificationSettingsToggled(this.enabled);

  @override
  List<Object?> get props => [enabled];
}

class NotificationReminderTimeChanged extends NotificationSettingsEvent {
  final ReminderTime time;

  const NotificationReminderTimeChanged(this.time);

  @override
  List<Object?> get props => [time];
}

/// Emitted when the OS-level notification permission status changes.
class NotificationPermissionStatusChanged extends NotificationSettingsEvent {
  final bool permissionDenied;

  const NotificationPermissionStatusChanged(this.permissionDenied);

  @override
  List<Object?> get props => [permissionDenied];
}
