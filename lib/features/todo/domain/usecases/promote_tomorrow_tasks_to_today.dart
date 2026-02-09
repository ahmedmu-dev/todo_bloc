import 'package:todo/core/usecases/usecase.dart';
import '../repositories/task_repository.dart';

/// Use case for promoting tasks scheduled for tomorrow to today.
class PromoteTomorrowTasksToToday
    implements UseCase<void, PromoteTasksParams> {
  final TaskRepository repository;

  const PromoteTomorrowTasksToToday(this.repository);

  @override
  Future<void> call(PromoteTasksParams params) {
    return repository.promoteTomorrowTasksToToday(params.now);
  }
}

/// Parameters for the promotion use case.
class PromoteTasksParams {
  final DateTime now;

  const PromoteTasksParams(this.now);
}

