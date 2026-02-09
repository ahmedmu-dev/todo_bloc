import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:todo/features/todo/domain/entities/notification_settings.dart';
import 'package:todo/features/todo/domain/repositories/notification_settings_repository.dart';
import 'package:todo/features/todo/domain/usecases/update_notification_settings.dart';

class _MockNotificationSettingsRepository extends Mock
    implements NotificationSettingsRepository {}

void main() {
  late _MockNotificationSettingsRepository repository;
  late UpdateNotificationSettings usecase;

  setUp(() {
    repository = _MockNotificationSettingsRepository();
    usecase = UpdateNotificationSettings(repository);
  });

  test('calls repository saveSettings with built settings', () async {
    const enabled = true;
    const reminderTime = ReminderTime(hour: 8, minute: 0);

    when(() => repository.saveSettings(any())).thenAnswer((_) async => {});

    await usecase(
      const UpdateNotificationSettingsParams(
        enabled: enabled,
        reminderTime: reminderTime,
      ),
    );

    final captured = verify(
      () => repository.saveSettings(captureAny()),
    ).captured.single as NotificationSettings;

    expect(captured.notificationsEnabled, enabled);
    expect(captured.reminderTime.hour, 8);
    expect(captured.reminderTime.minute, 0);
  });

  test('propagates exceptions from repository', () async {
    when(() => repository.saveSettings(any()))
        .thenThrow(Exception('failure'));

    expect(
      () => usecase(
        const UpdateNotificationSettingsParams(
          enabled: false,
          reminderTime: ReminderTime(hour: 20, minute: 0),
        ),
      ),
      throwsA(isA<Exception>()),
    );
  });
}
