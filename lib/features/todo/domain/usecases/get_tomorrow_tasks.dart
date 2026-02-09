import 'package:todo/core/usecases/usecase.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Use case for retrieving all tasks scheduled for tomorrow.
class GetTomorrowTasks implements UseCase<List<Task>, NoParams> {
  final TaskRepository repository;

  const GetTomorrowTasks(this.repository);

  @override
  Future<List<Task>> call(NoParams params) {
    return repository.getTomorrowTasks();
  }
}

