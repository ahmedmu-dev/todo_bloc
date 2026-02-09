import 'package:hive_flutter/hive_flutter.dart';

import 'datasources/notification_settings_local_data_source.dart';
import 'datasources/task_local_data_source.dart';
import 'models/notification_settings_model.dart';
import 'models/task_model.dart';

/// Helper responsible for initializing Hive for the todo feature.
///
/// This lives in the data layer and is intended to be called once at app
/// startup, before any repositories are used.
class TodoDataInitializer {
  const TodoDataInitializer._();

  /// Initializes Hive and opens the boxes required for this feature.
  static Future<TodoDataContainers> init() async {
    await Hive.initFlutter();

    // Register type adapters (idempotent if called once).
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TaskModelAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(NotificationSettingsModelAdapter());
    }

    final tasksBox = await Hive.openBox<TaskModel>(TaskStorageKeys.tasksBox);
    final settingsBox = await Hive.openBox<NotificationSettingsModel>(
      NotificationStorageKeys.settingsBox,
    );

    final taskLocalDataSource = TaskLocalDataSourceImpl(tasksBox);
    final notificationLocalDataSource = NotificationSettingsLocalDataSourceImpl(
      settingsBox,
    );

    return TodoDataContainers(
      taskLocalDataSource: taskLocalDataSource,
      notificationSettingsLocalDataSource: notificationLocalDataSource,
    );
  }
}

/// Simple holder for data-layer singletons created during initialization.
class TodoDataContainers {
  final TaskLocalDataSource taskLocalDataSource;
  final NotificationSettingsLocalDataSource notificationSettingsLocalDataSource;

  const TodoDataContainers({
    required this.taskLocalDataSource,
    required this.notificationSettingsLocalDataSource,
  });
}
