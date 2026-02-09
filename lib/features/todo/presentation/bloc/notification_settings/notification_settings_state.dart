part of 'notification_settings_bloc.dart';

enum NotificationSettingsStatus { initial, loading, success, failure }

class NotificationSettingsState extends Equatable {
  final NotificationSettingsStatus status;
  final NotificationSettings? settings;
  final bool permissionDenied;
  final String? errorMessage;

  const NotificationSettingsState({
    this.status = NotificationSettingsStatus.initial,
    this.settings,
    this.permissionDenied = false,
    this.errorMessage,
  });

  NotificationSettingsState copyWith({
    NotificationSettingsStatus? status,
    NotificationSettings? settings,
    bool? permissionDenied,
    String? errorMessage,
  }) {
    return NotificationSettingsState(
      status: status ?? this.status,
      settings: settings ?? this.settings,
      permissionDenied: permissionDenied ?? this.permissionDenied,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, settings, permissionDenied, errorMessage];
}
