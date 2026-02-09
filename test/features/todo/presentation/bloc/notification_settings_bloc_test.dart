import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:todo/core/usecases/usecase.dart';
import 'package:todo/features/todo/domain/entities/notification_settings.dart';
import 'package:todo/features/todo/domain/usecases/get_notification_settings.dart';
import 'package:todo/features/todo/domain/usecases/update_notification_settings.dart';
import 'package:todo/features/todo/presentation/bloc/notification_settings/notification_settings_bloc.dart';

class _MockGetNotificationSettings extends Mock
    implements GetNotificationSettings {}

class _MockUpdateNotificationSettings extends Mock
    implements UpdateNotificationSettings {}

void main() {
  late _MockGetNotificationSettings getNotificationSettings;
  late _MockUpdateNotificationSettings updateNotificationSettings;

  setUp(() {
    getNotificationSettings = _MockGetNotificationSettings();
    updateNotificationSettings = _MockUpdateNotificationSettings();
  });

  const sampleSettings = NotificationSettings(
    notificationsEnabled: true,
    reminderTime: ReminderTime(hour: 9, minute: 0),
  );

  blocTest<NotificationSettingsBloc, NotificationSettingsState>(
    'emits loading then success on NotificationSettingsRequested',
    build: () {
      when(
        () => getNotificationSettings(const NoParams()),
      ).thenAnswer((_) async => sampleSettings);
      return NotificationSettingsBloc(
        getNotificationSettings: getNotificationSettings,
        updateNotificationSettings: updateNotificationSettings,
      );
    },
    act: (bloc) => bloc.add(const NotificationSettingsRequested()),
    expect: () => [
      const NotificationSettingsState(
        status: NotificationSettingsStatus.loading,
      ),
      const NotificationSettingsState(
        status: NotificationSettingsStatus.success,
        settings: sampleSettings,
      ),
    ],
  );

  blocTest<NotificationSettingsBloc, NotificationSettingsState>(
    'emits failure when loading settings throws',
    build: () {
      when(
        () => getNotificationSettings(const NoParams()),
      ).thenThrow(Exception('failure'));
      return NotificationSettingsBloc(
        getNotificationSettings: getNotificationSettings,
        updateNotificationSettings: updateNotificationSettings,
      );
    },
    act: (bloc) => bloc.add(const NotificationSettingsRequested()),
    expect: () => [
      const NotificationSettingsState(
        status: NotificationSettingsStatus.loading,
      ),
      const NotificationSettingsState(
        status: NotificationSettingsStatus.failure,
        errorMessage: 'Failed to load notification settings.',
      ),
    ],
  );

  blocTest<NotificationSettingsBloc, NotificationSettingsState>(
    'updates permissionDenied on NotificationPermissionStatusChanged',
    build: () => NotificationSettingsBloc(
      getNotificationSettings: getNotificationSettings,
      updateNotificationSettings: updateNotificationSettings,
    ),
    act: (bloc) => bloc.add(const NotificationPermissionStatusChanged(true)),
    expect: () => [const NotificationSettingsState(permissionDenied: true)],
  );

  blocTest<NotificationSettingsBloc, NotificationSettingsState>(
    'emits loading then success when toggling settings',
    build: () {
      when(
        () => getNotificationSettings(const NoParams()),
      ).thenAnswer((_) async => sampleSettings);
      when(() => updateNotificationSettings(any())).thenAnswer((_) async {});
      return NotificationSettingsBloc(
        getNotificationSettings: getNotificationSettings,
        updateNotificationSettings: updateNotificationSettings,
      );
    },
    seed: () => const NotificationSettingsState(
      status: NotificationSettingsStatus.success,
      settings: sampleSettings,
    ),
    act: (bloc) => bloc.add(const NotificationSettingsToggled(false)),
    expect: () => [
      const NotificationSettingsState(
        status: NotificationSettingsStatus.loading,
        settings: sampleSettings,
      ),
      const NotificationSettingsState(
        status: NotificationSettingsStatus.success,
        settings: NotificationSettings(
          notificationsEnabled: false,
          reminderTime: ReminderTime(hour: 9, minute: 0),
        ),
      ),
    ],
  );

  blocTest<NotificationSettingsBloc, NotificationSettingsState>(
    'emits failure when updateNotificationSettings throws',
    build: () {
      when(
        () => getNotificationSettings(const NoParams()),
      ).thenAnswer((_) async => sampleSettings);
      when(
        () => updateNotificationSettings(any()),
      ).thenThrow(Exception('failure'));
      return NotificationSettingsBloc(
        getNotificationSettings: getNotificationSettings,
        updateNotificationSettings: updateNotificationSettings,
      );
    },
    seed: () => const NotificationSettingsState(
      status: NotificationSettingsStatus.success,
      settings: sampleSettings,
    ),
    act: (bloc) => bloc.add(const NotificationSettingsToggled(false)),
    expect: () => [
      const NotificationSettingsState(
        status: NotificationSettingsStatus.loading,
        settings: sampleSettings,
      ),
      const NotificationSettingsState(
        status: NotificationSettingsStatus.failure,
        settings: sampleSettings,
        errorMessage: 'Failed to update notification settings.',
      ),
    ],
  );
}
