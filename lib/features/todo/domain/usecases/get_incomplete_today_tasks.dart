import 'package:todo/core/usecases/usecase.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Use case for retrieving all incomplete tasks scheduled for today.
class GetIncompleteTodayTasks
    implements UseCase<List<Task>, NoParams> {
  final TaskRepository repository;

  const GetIncompleteTodayTasks(this.repository);

  @override
  Future<List<Task>> call(NoParams params) {
    return repository.getIncompleteTodayTasks();
  }
}

