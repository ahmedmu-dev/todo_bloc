import 'package:hive/hive.dart';

import '../models/notification_settings_model.dart';

/// Keys and box names used by the notification settings data source.
class NotificationStorageKeys {
  static const String settingsBox = 'notification_settings_box';
  static const String settingsKey = 'settings';
}

/// Local data source for persisting notification settings.
abstract class NotificationSettingsLocalDataSource {
  Future<NotificationSettingsModel?> getSettings();
  Future<void> saveSettings(NotificationSettingsModel settings);
}

/// Hive-based implementation of [NotificationSettingsLocalDataSource].
class NotificationSettingsLocalDataSourceImpl
    implements NotificationSettingsLocalDataSource {
  final Box<NotificationSettingsModel> _settingsBox;

  NotificationSettingsLocalDataSourceImpl(this._settingsBox);

  @override
  Future<NotificationSettingsModel?> getSettings() async {
    return _settingsBox.get(NotificationStorageKeys.settingsKey);
  }

  @override
  Future<void> saveSettings(NotificationSettingsModel settings) async {
    await _settingsBox.put(NotificationStorageKeys.settingsKey, settings);
  }
}
