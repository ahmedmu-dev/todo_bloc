import '../../domain/entities/notification_settings.dart';
import '../../domain/repositories/notification_settings_repository.dart';
import '../datasources/notification_settings_local_data_source.dart';
import '../models/notification_settings_model.dart';

/// Concrete implementation of [NotificationSettingsRepository] backed by Hive.
class NotificationSettingsRepositoryImpl
    implements NotificationSettingsRepository {
  final NotificationSettingsLocalDataSource localDataSource;

  NotificationSettingsRepositoryImpl(this.localDataSource);

  @override
  Future<NotificationSettings> getSettings() async {
    final model = await localDataSource.getSettings();

    // Provide a sensible default if no settings have been saved yet.
    if (model == null) {
      // Default: notifications disabled, reminder at 20:00.
      return const NotificationSettings(
        notificationsEnabled: false,
        reminderTime: ReminderTime(hour: 20, minute: 0),
      );
    }

    return model.toEntity();
  }

  @override
  Future<void> saveSettings(NotificationSettings settings) async {
    final model = NotificationSettingsModel.fromEntity(settings);
    await localDataSource.saveSettings(model);
  }
}
