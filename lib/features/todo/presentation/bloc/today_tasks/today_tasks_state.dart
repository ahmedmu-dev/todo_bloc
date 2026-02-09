part of 'today_tasks_bloc.dart';

enum TodayTasksStatus { initial, loading, success, failure }

class TodayTasksState extends Equatable {
  final TodayTasksStatus status;
  final List<Task> tasks;
  final String? errorMessage;

  const TodayTasksState({
    this.status = TodayTasksStatus.initial,
    this.tasks = const [],
    this.errorMessage,
  });

  TodayTasksState copyWith({
    TodayTasksStatus? status,
    List<Task>? tasks,
    String? errorMessage,
  }) {
    return TodayTasksState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, tasks, errorMessage];
}
