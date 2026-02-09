part of 'tomorrow_tasks_bloc.dart';

enum TomorrowTasksStatus { initial, loading, success, failure }

class TomorrowTasksState extends Equatable {
  final TomorrowTasksStatus status;
  final List<Task> tasks;
  final String? errorMessage;

  const TomorrowTasksState({
    this.status = TomorrowTasksStatus.initial,
    this.tasks = const [],
    this.errorMessage,
  });

  TomorrowTasksState copyWith({
    TomorrowTasksStatus? status,
    List<Task>? tasks,
    String? errorMessage,
  }) {
    return TomorrowTasksState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, tasks, errorMessage];
}

