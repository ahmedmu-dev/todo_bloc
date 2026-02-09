import 'package:equatable/equatable.dart';

/// Represents a time of day in a framework-agnostic way.
///
/// Uses 24-hour format and avoids relying on Flutter types like [TimeOfDay]
/// to keep the domain layer independent of UI frameworks.
class ReminderTime extends Equatable {
  final int hour; // 0–23
  final int minute; // 0–59

  const ReminderTime({required this.hour, required this.minute})
    : assert(hour >= 0 && hour <= 23),
      assert(minute >= 0 && minute <= 59);

  @override
  List<Object?> get props => [hour, minute];

  ReminderTime copyWith({int? hour, int? minute}) {
    return ReminderTime(hour: hour ?? this.hour, minute: minute ?? this.minute);
  }
}

/// Represents the user's notification preferences.
class NotificationSettings extends Equatable {
  final bool notificationsEnabled;
  final ReminderTime reminderTime;

  const NotificationSettings({
    required this.notificationsEnabled,
    required this.reminderTime,
  });

  @override
  List<Object?> get props => [notificationsEnabled, reminderTime];

  NotificationSettings copyWith({
    bool? notificationsEnabled,
    ReminderTime? reminderTime,
  }) {
    return NotificationSettings(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
    );
  }
}
