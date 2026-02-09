part of 'tomorrow_tasks_bloc.dart';

abstract class TomorrowTasksEvent extends Equatable {
  const TomorrowTasksEvent();

  @override
  List<Object?> get props => [];
}

class TomorrowTasksStarted extends TomorrowTasksEvent {
  const TomorrowTasksStarted();
}

class TomorrowTasksRefreshed extends TomorrowTasksEvent {
  const TomorrowTasksRefreshed();
}

class TomorrowTaskAdded extends TomorrowTasksEvent {
  final String title;

  const TomorrowTaskAdded(this.title);

  @override
  List<Object?> get props => [title];
}

class TomorrowTaskTitleUpdated extends TomorrowTasksEvent {
  final String taskId;
  final String newTitle;

  const TomorrowTaskTitleUpdated(this.taskId, this.newTitle);

  @override
  List<Object?> get props => [taskId, newTitle];
}

class TomorrowTaskDeleted extends TomorrowTasksEvent {
  final String taskId;

  const TomorrowTaskDeleted(this.taskId);

  @override
  List<Object?> get props => [taskId];
}
