part of 'today_tasks_bloc.dart';

abstract class TodayTasksEvent extends Equatable {
  const TodayTasksEvent();

  @override
  List<Object?> get props => [];
}

class TodayTasksStarted extends TodayTasksEvent {
  const TodayTasksStarted();
}

class TodayTasksRefreshed extends TodayTasksEvent {
  const TodayTasksRefreshed();
}

class TodayTaskAdded extends TodayTasksEvent {
  final String title;

  const TodayTaskAdded(this.title);

  @override
  List<Object?> get props => [title];
}

class TodayTaskCompleted extends TodayTasksEvent {
  final String taskId;

  const TodayTaskCompleted(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

class TodayTaskUncompleted extends TodayTasksEvent {
  final String taskId;

  const TodayTaskUncompleted(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

class TodayTaskTitleUpdated extends TodayTasksEvent {
  final String taskId;
  final String newTitle;

  const TodayTaskTitleUpdated(this.taskId, this.newTitle);

  @override
  List<Object?> get props => [taskId, newTitle];
}

class TodayTaskDeleted extends TodayTasksEvent {
  final String taskId;

  const TodayTaskDeleted(this.taskId);

  @override
  List<Object?> get props => [taskId];
}
