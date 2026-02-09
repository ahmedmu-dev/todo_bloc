import 'package:todo/core/usecases/usecase.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Use case for retrieving all tasks scheduled for today.
class GetTodayTasks implements UseCase<List<Task>, NoParams> {
  final TaskRepository repository;

  const GetTodayTasks(this.repository);

  @override
  Future<List<Task>> call(NoParams params) {
    return repository.getTodayTasks();
  }
}

