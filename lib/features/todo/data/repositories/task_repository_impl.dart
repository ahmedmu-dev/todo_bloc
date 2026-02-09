import 'dart:async';

import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_local_data_source.dart';
import '../models/task_model.dart';

/// Concrete implementation of [TaskRepository] using a local Hive data source.
class TaskRepositoryImpl implements TaskRepository {
  final TaskLocalDataSource localDataSource;

  TaskRepositoryImpl(this.localDataSource);

  @override
  Future<List<Task>> getTasksForDay(TaskDay day) async {
    final models = await localDataSource.getTasksForDay(day);
    return models.map((m) => m.toEntity()).toList(growable: false);
  }

  @override
  Future<List<Task>> getTodayTasks() {
    return getTasksForDay(TaskDay.today);
  }

  @override
  Future<List<Task>> getTomorrowTasks() {
    return getTasksForDay(TaskDay.tomorrow);
  }

  @override
  Future<Task> addTaskForToday(String title) async {
    final now = DateTime.now().toUtc();
    final id = now.microsecondsSinceEpoch.toString();

    final model = TaskModel(
      id: id,
      title: title,
      isCompleted: false,
      day: TaskDay.today,
      createdAt: now,
    );

    await localDataSource.addTask(model);
    return model.toEntity();
  }

  @override
  Future<Task> addTaskForTomorrow(String title) async {
    final now = DateTime.now().toUtc();
    final id = now.microsecondsSinceEpoch.toString();

    final model = TaskModel(
      id: id,
      title: title,
      isCompleted: false,
      day: TaskDay.tomorrow,
      createdAt: now,
    );

    await localDataSource.addTask(model);
    return model.toEntity();
  }

  @override
  Future<Task> updateTaskTitle(String taskId, String newTitle) async {
    final existing = await localDataSource.getTaskById(taskId);
    if (existing == null) {
      throw StateError('Task not found');
    }

    final updated = TaskModel(
      id: existing.id,
      title: newTitle,
      isCompleted: existing.isCompleted,
      day: existing.day,
      createdAt: existing.createdAt,
      completedAt: existing.completedAt,
    );

    await localDataSource.updateTask(updated);
    return updated.toEntity();
  }

  @override
  Future<void> deleteTask(String taskId) async {
    await localDataSource.deleteTask(taskId);
  }

  @override
  Future<Task> completeTask(String taskId, DateTime completedAt) async {
    final existing = await localDataSource.getTaskById(taskId);
    if (existing == null) {
      throw StateError('Task not found');
    }

    final updated = TaskModel(
      id: existing.id,
      title: existing.title,
      isCompleted: true,
      day: existing.day,
      createdAt: existing.createdAt,
      completedAt: completedAt.toUtc(),
    );

    await localDataSource.updateTask(updated);
    return updated.toEntity();
  }

  @override
  Future<Task> uncompleteTask(String taskId) async {
    final existing = await localDataSource.getTaskById(taskId);
    if (existing == null) {
      throw StateError('Task not found');
    }

    final updated = TaskModel(
      id: existing.id,
      title: existing.title,
      isCompleted: false,
      day: existing.day,
      createdAt: existing.createdAt,
      completedAt: null,
    );

    await localDataSource.updateTask(updated);
    return updated.toEntity();
  }

  @override
  Future<List<Task>> getIncompleteTodayTasks() async {
    final todayModels = await localDataSource.getTasksForDay(TaskDay.today);
    final incomplete = todayModels.where((task) => !task.isCompleted).toList(growable: false);
    return incomplete.map((m) => m.toEntity()).toList(growable: false);
  }

  @override
  Future<void> promoteTomorrowTasksToToday(DateTime now) async {
    // Promotion logic is simple: all tasks marked as tomorrow are changed to
    // today. The caller decides when to invoke this (e.g. around midnight).
    final allTasks = await localDataSource.getAllTasks();
    final updatedTasks = <TaskModel>[];

    for (final task in allTasks) {
      if (task.day == TaskDay.tomorrow) {
        updatedTasks.add(
          TaskModel(
            id: task.id,
            title: task.title,
            isCompleted: task.isCompleted,
            day: TaskDay.today,
            createdAt: task.createdAt,
            completedAt: task.completedAt,
          ),
        );
      }
    }

    for (final task in updatedTasks) {
      await localDataSource.updateTask(task);
    }
  }
}
