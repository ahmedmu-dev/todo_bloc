import '../entities/notification_settings.dart';

/// Contract for persisting and retrieving notification-related settings.
abstract class NotificationSettingsRepository {
  /// Gets the current notification settings.
  Future<NotificationSettings> getSettings();

  /// Persists the given [settings].
  Future<void> saveSettings(NotificationSettings settings);
}

