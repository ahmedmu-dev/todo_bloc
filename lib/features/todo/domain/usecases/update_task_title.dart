import 'package:todo/core/usecases/usecase.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Use case for updating a task's title.
class UpdateTaskTitle implements UseCase<Task, UpdateTaskTitleParams> {
  final TaskRepository repository;

  const UpdateTaskTitle(this.repository);

  @override
  Future<Task> call(UpdateTaskTitleParams params) {
    return repository.updateTaskTitle(params.taskId, params.newTitle);
  }
}

/// Parameters required to update a task title.
class UpdateTaskTitleParams {
  final String taskId;
  final String newTitle;

  const UpdateTaskTitleParams({
    required this.taskId,
    required this.newTitle,
  });
}
