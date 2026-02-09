import 'package:todo/core/usecases/usecase.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Use case for marking a completed task as incomplete again.
class UncompleteTask implements UseCase<Task, UncompleteTaskParams> {
  final TaskRepository repository;

  const UncompleteTask(this.repository);

  @override
  Future<Task> call(UncompleteTaskParams params) {
    return repository.uncompleteTask(params.taskId);
  }
}

/// Parameters required to uncomplete a task.
class UncompleteTaskParams {
  final String taskId;

  const UncompleteTaskParams(this.taskId);
}
