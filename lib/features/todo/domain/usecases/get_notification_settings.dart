import 'package:todo/core/usecases/usecase.dart';
import '../entities/notification_settings.dart';
import '../repositories/notification_settings_repository.dart';

/// Use case for retrieving the current notification settings.
class GetNotificationSettings
    implements UseCase<NotificationSettings, NoParams> {
  final NotificationSettingsRepository repository;

  const GetNotificationSettings(this.repository);

  @override
  Future<NotificationSettings> call(NoParams params) {
    return repository.getSettings();
  }
}

