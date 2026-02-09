import '../entities/task.dart';

/// Contract for all task-related persistence and retrieval.
///
/// Implementations live in the data layer and may use Hive, SQLite, or any
/// other storage or service as long as they satisfy this interface.
abstract class TaskRepository {
  /// Returns all tasks for the given logical day.
  Future<List<Task>> getTasksForDay(TaskDay day);

  /// Convenience method for tasks scheduled for today.
  Future<List<Task>> getTodayTasks();

  /// Convenience method for tasks scheduled for tomorrow.
  Future<List<Task>> getTomorrowTasks();

  /// Creates a new task for today with the given [title].
  Future<Task> addTaskForToday(String title);

  /// Creates a new task for tomorrow with the given [title].
  ///
  /// Implementations are responsible for generating an id and timestamps.
  Future<Task> addTaskForTomorrow(String title);

  /// Updates the title of the task with [taskId]. Returns the updated [Task].
  Future<Task> updateTaskTitle(String taskId, String newTitle);

  /// Deletes the task with [taskId].
  Future<void> deleteTask(String taskId);

  /// Marks the task with [taskId] as completed at [completedAt].
  ///
  /// Returns the updated [Task].
  Future<Task> completeTask(String taskId, DateTime completedAt);

  /// Marks the task with [taskId] as incomplete again (undo completion).
  ///
  /// Returns the updated [Task].
  Future<Task> uncompleteTask(String taskId);

  /// Returns all incomplete tasks scheduled for today.
  Future<List<Task>> getIncompleteTodayTasks();

  /// Promotes all tasks scheduled for tomorrow to today.
  ///
  /// The [now] parameter allows the implementation to decide whether promotion
  /// should occur (e.g. around local midnight).
  Future<void> promoteTomorrowTasksToToday(DateTime now);
}
