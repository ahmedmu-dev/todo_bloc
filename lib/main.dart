import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'features/todo/data/repositories/notification_settings_repository_impl.dart';
import 'features/todo/data/repositories/task_repository_impl.dart';
import 'features/todo/data/todo_data_initializer.dart';
import 'features/todo/domain/repositories/notification_settings_repository.dart';
import 'features/todo/domain/repositories/task_repository.dart';
import 'features/todo/domain/usecases/add_task_for_today.dart';
import 'features/todo/domain/usecases/add_task_for_tomorrow.dart';
import 'features/todo/domain/usecases/complete_task.dart';
import 'features/todo/domain/usecases/delete_task.dart';
import 'features/todo/domain/usecases/get_notification_settings.dart';
import 'features/todo/domain/usecases/get_today_tasks.dart';
import 'features/todo/domain/usecases/get_tomorrow_tasks.dart';
import 'features/todo/domain/usecases/uncomplete_task.dart';
import 'features/todo/domain/usecases/update_notification_settings.dart';
import 'features/todo/domain/usecases/update_task_title.dart';
import 'features/todo/presentation/bloc/notification_settings/notification_settings_bloc.dart';
import 'features/todo/presentation/bloc/today_tasks/today_tasks_bloc.dart';
import 'features/todo/presentation/bloc/tomorrow_tasks/tomorrow_tasks_bloc.dart';
import 'features/todo/presentation/pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize data layer (Hive, boxes, etc.).
  final dataContainers = await TodoDataInitializer.init();

  // Repositories.
  final TaskRepository taskRepository = TaskRepositoryImpl(
    dataContainers.taskLocalDataSource,
  );
  final NotificationSettingsRepository notificationSettingsRepository =
      NotificationSettingsRepositoryImpl(
        dataContainers.notificationSettingsLocalDataSource,
      );

  // Use cases.
  final getTodayTasks = GetTodayTasks(taskRepository);
  final getTomorrowTasks = GetTomorrowTasks(taskRepository);
  final addTaskForToday = AddTaskForToday(taskRepository);
  final addTaskForTomorrow = AddTaskForTomorrow(taskRepository);
  final completeTask = CompleteTask(taskRepository);
  final uncompleteTask = UncompleteTask(taskRepository);
  final updateTaskTitle = UpdateTaskTitle(taskRepository);
  final deleteTask = DeleteTask(taskRepository);

  final getNotificationSettings = GetNotificationSettings(
    notificationSettingsRepository,
  );
  final updateNotificationSettings = UpdateNotificationSettings(
    notificationSettingsRepository,
  );

  runApp(
    TodoApp(
      getTodayTasks: getTodayTasks,
      getTomorrowTasks: getTomorrowTasks,
      addTaskForToday: addTaskForToday,
      addTaskForTomorrow: addTaskForTomorrow,
      completeTask: completeTask,
      uncompleteTask: uncompleteTask,
      updateTaskTitle: updateTaskTitle,
      deleteTask: deleteTask,
      getNotificationSettings: getNotificationSettings,
      updateNotificationSettings: updateNotificationSettings,
    ),
  );
}

class TodoApp extends StatelessWidget {
  final GetTodayTasks getTodayTasks;
  final GetTomorrowTasks getTomorrowTasks;
  final AddTaskForToday addTaskForToday;
  final AddTaskForTomorrow addTaskForTomorrow;
  final CompleteTask completeTask;
  final UncompleteTask uncompleteTask;
  final UpdateTaskTitle updateTaskTitle;
  final DeleteTask deleteTask;
  final GetNotificationSettings getNotificationSettings;
  final UpdateNotificationSettings updateNotificationSettings;

  const TodoApp({
    super.key,
    required this.getTodayTasks,
    required this.getTomorrowTasks,
    required this.addTaskForToday,
    required this.addTaskForTomorrow,
    required this.completeTask,
    required this.uncompleteTask,
    required this.updateTaskTitle,
    required this.deleteTask,
    required this.getNotificationSettings,
    required this.updateNotificationSettings,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TodayTasksBloc>(
          create: (_) => TodayTasksBloc(
            getTodayTasks: getTodayTasks,
            addTaskForToday: addTaskForToday,
            completeTask: completeTask,
            uncompleteTask: uncompleteTask,
            updateTaskTitle: updateTaskTitle,
            deleteTask: deleteTask,
          )..add(const TodayTasksStarted()),
        ),
        BlocProvider<TomorrowTasksBloc>(
          create: (_) => TomorrowTasksBloc(
            getTomorrowTasks: getTomorrowTasks,
            addTaskForTomorrow: addTaskForTomorrow,
            updateTaskTitle: updateTaskTitle,
            deleteTask: deleteTask,
          )..add(const TomorrowTasksStarted()),
        ),
        BlocProvider<NotificationSettingsBloc>(
          create: (_) => NotificationSettingsBloc(
            getNotificationSettings: getNotificationSettings,
            updateNotificationSettings: updateNotificationSettings,
          )..add(const NotificationSettingsRequested()),
        ),
      ],
      child: MaterialApp(
        title: 'Todo',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const HomePage(),
      ),
    );
  }
}
