import 'package:hive/hive.dart';

import '../../domain/entities/notification_settings.dart';

/// Hive-backed model for persisting [NotificationSettings].
class NotificationSettingsModel {
  final bool notificationsEnabled;
  final int reminderHour;
  final int reminderMinute;

  const NotificationSettingsModel({
    required this.notificationsEnabled,
    required this.reminderHour,
    required this.reminderMinute,
  });

  NotificationSettings toEntity() {
    return NotificationSettings(
      notificationsEnabled: notificationsEnabled,
      reminderTime: ReminderTime(hour: reminderHour, minute: reminderMinute),
    );
  }

  factory NotificationSettingsModel.fromEntity(NotificationSettings settings) {
    return NotificationSettingsModel(
      notificationsEnabled: settings.notificationsEnabled,
      reminderHour: settings.reminderTime.hour,
      reminderMinute: settings.reminderTime.minute,
    );
  }
}

/// Manual Hive adapter for [NotificationSettingsModel].
class NotificationSettingsModelAdapter
    extends TypeAdapter<NotificationSettingsModel> {
  @override
  final int typeId = 1;

  @override
  NotificationSettingsModel read(BinaryReader reader) {
    final enabled = reader.readBool();
    final hour = reader.readInt();
    final minute = reader.readInt();

    return NotificationSettingsModel(
      notificationsEnabled: enabled,
      reminderHour: hour,
      reminderMinute: minute,
    );
  }

  @override
  void write(BinaryWriter writer, NotificationSettingsModel obj) {
    writer
      ..writeBool(obj.notificationsEnabled)
      ..writeInt(obj.reminderHour)
      ..writeInt(obj.reminderMinute);
  }
}
