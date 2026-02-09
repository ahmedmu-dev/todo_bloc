import 'package:todo/core/usecases/usecase.dart';
import '../entities/notification_settings.dart';
import '../repositories/notification_settings_repository.dart';

/// Use case for updating notification settings.
class UpdateNotificationSettings
    implements UseCase<void, UpdateNotificationSettingsParams> {
  final NotificationSettingsRepository repository;

  const UpdateNotificationSettings(this.repository);

  @override
  Future<void> call(UpdateNotificationSettingsParams params) {
    final settings = NotificationSettings(
      notificationsEnabled: params.enabled,
      reminderTime: params.reminderTime,
    );
    return repository.saveSettings(settings);
  }
}

/// Parameters required to update notification settings.
class UpdateNotificationSettingsParams {
  final bool enabled;
  final ReminderTime reminderTime;

  const UpdateNotificationSettingsParams({
    required this.enabled,
    required this.reminderTime,
  });
}

