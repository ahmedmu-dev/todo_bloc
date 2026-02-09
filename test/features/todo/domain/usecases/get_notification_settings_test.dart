import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:todo/core/usecases/usecase.dart';
import 'package:todo/features/todo/domain/entities/notification_settings.dart';
import 'package:todo/features/todo/domain/repositories/notification_settings_repository.dart';
import 'package:todo/features/todo/domain/usecases/get_notification_settings.dart';

class _MockNotificationSettingsRepository extends Mock
    implements NotificationSettingsRepository {}

void main() {
  late _MockNotificationSettingsRepository repository;
  late GetNotificationSettings usecase;

  setUp(() {
    repository = _MockNotificationSettingsRepository();
    usecase = GetNotificationSettings(repository);
  });

  test('returns settings on success', () async {
    const settings = NotificationSettings(
      notificationsEnabled: true,
      reminderTime: ReminderTime(hour: 9, minute: 30),
    );

    when(() => repository.getSettings()).thenAnswer((_) async => settings);

    final result = await usecase(const NoParams());

    expect(result, settings);
    verify(() => repository.getSettings()).called(1);
  });

  test('propagates exceptions from repository', () async {
    when(() => repository.getSettings()).thenThrow(Exception('failure'));

    expect(
      () => usecase(const NoParams()),
      throwsA(isA<Exception>()),
    );
  });
}
