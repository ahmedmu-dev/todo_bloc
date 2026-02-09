import 'package:todo/core/usecases/usecase.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Use case for creating a new task scheduled for tomorrow.
class AddTaskForTomorrow
    implements UseCase<Task, AddTaskForTomorrowParams> {
  final TaskRepository repository;

  const AddTaskForTomorrow(this.repository);

  @override
  Future<Task> call(AddTaskForTomorrowParams params) {
    return repository.addTaskForTomorrow(params.title);
  }
}

/// Parameters required to add a task for tomorrow.
class AddTaskForTomorrowParams {
  final String title;

  const AddTaskForTomorrowParams(this.title);
}

