import 'package:todo/core/usecases/usecase.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Use case for creating a new task scheduled for today.
class AddTaskForToday implements UseCase<Task, AddTaskForTodayParams> {
  final TaskRepository repository;

  const AddTaskForToday(this.repository);

  @override
  Future<Task> call(AddTaskForTodayParams params) {
    return repository.addTaskForToday(params.title);
  }
}

/// Parameters required to add a task for today.
class AddTaskForTodayParams {
  final String title;

  const AddTaskForTodayParams(this.title);
}
