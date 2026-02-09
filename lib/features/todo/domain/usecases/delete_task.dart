import 'package:todo/core/usecases/usecase.dart';
import '../repositories/task_repository.dart';

/// Use case for deleting a task.
class DeleteTask implements UseCase<void, DeleteTaskParams> {
  final TaskRepository repository;

  const DeleteTask(this.repository);

  @override
  Future<void> call(DeleteTaskParams params) {
    return repository.deleteTask(params.taskId);
  }
}

/// Parameters required to delete a task.
class DeleteTaskParams {
  final String taskId;

  const DeleteTaskParams(this.taskId);
}
