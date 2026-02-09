import 'package:todo/core/usecases/usecase.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Use case for marking a task as completed.
class CompleteTask implements UseCase<Task, CompleteTaskParams> {
  final TaskRepository repository;

  const CompleteTask(this.repository);

  @override
  Future<Task> call(CompleteTaskParams params) {
    return repository.completeTask(params.taskId, params.completedAt);
  }
}

/// Parameters required to complete a task.
class CompleteTaskParams {
  final String taskId;
  final DateTime completedAt;

  const CompleteTaskParams({
    required this.taskId,
    required this.completedAt,
  });
}

