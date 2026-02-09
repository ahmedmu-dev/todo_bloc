import 'package:hive/hive.dart';

import '../../domain/entities/task.dart';
import '../models/task_model.dart';

/// Keys and box names used by the task local data source.
class TaskStorageKeys {
  static const String tasksBox = 'tasks_box';
}

/// Local data source for reading and writing tasks.
abstract class TaskLocalDataSource {
  Future<List<TaskModel>> getTasksForDay(TaskDay day);
  Future<TaskModel?> getTaskById(String id);
  Future<void> addTask(TaskModel task);
  Future<void> updateTask(TaskModel task);
  Future<void> deleteTask(String id);
  Future<List<TaskModel>> getAllTasks();
}

/// Hive-based implementation of [TaskLocalDataSource].
class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  final Box<TaskModel> _tasksBox;

  TaskLocalDataSourceImpl(this._tasksBox);

  @override
  Future<List<TaskModel>> getTasksForDay(TaskDay day) async {
    return _tasksBox.values
        .where((task) => task.day == day)
        .toList(growable: false);
  }

  @override
  Future<TaskModel?> getTaskById(String id) async {
    try {
      return _tasksBox.values.firstWhere((task) => task.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> addTask(TaskModel task) async {
    await _tasksBox.put(task.id, task);
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    await _tasksBox.put(task.id, task);
  }

  @override
  Future<void> deleteTask(String id) async {
    await _tasksBox.delete(id);
  }

  @override
  Future<List<TaskModel>> getAllTasks() async {
    return _tasksBox.values.toList(growable: false);
  }
}
