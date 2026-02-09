import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/usecases/usecase.dart';
import '../../../domain/entities/task.dart';
import '../../../domain/usecases/add_task_for_today.dart';
import '../../../domain/usecases/complete_task.dart';
import '../../../domain/usecases/delete_task.dart';
import '../../../domain/usecases/uncomplete_task.dart';
import '../../../domain/usecases/get_today_tasks.dart';
import '../../../domain/usecases/update_task_title.dart';

part 'today_tasks_event.dart';
part 'today_tasks_state.dart';

class TodayTasksBloc extends Bloc<TodayTasksEvent, TodayTasksState> {
  final GetTodayTasks _getTodayTasks;
  final AddTaskForToday _addTaskForToday;
  final CompleteTask _completeTask;
  final UncompleteTask _uncompleteTask;
  final UpdateTaskTitle _updateTaskTitle;
  final DeleteTask _deleteTask;

  TodayTasksBloc({
    required GetTodayTasks getTodayTasks,
    required AddTaskForToday addTaskForToday,
    required CompleteTask completeTask,
    required UncompleteTask uncompleteTask,
    required UpdateTaskTitle updateTaskTitle,
    required DeleteTask deleteTask,
  }) : _getTodayTasks = getTodayTasks,
       _addTaskForToday = addTaskForToday,
       _completeTask = completeTask,
       _uncompleteTask = uncompleteTask,
       _updateTaskTitle = updateTaskTitle,
       _deleteTask = deleteTask,
       super(const TodayTasksState()) {
    on<TodayTasksStarted>(_onStarted);
    on<TodayTasksRefreshed>(_onRefreshed);
    on<TodayTaskAdded>(_onTaskAdded);
    on<TodayTaskCompleted>(_onTaskCompleted);
    on<TodayTaskUncompleted>(_onTaskUncompleted);
    on<TodayTaskTitleUpdated>(_onTaskTitleUpdated);
    on<TodayTaskDeleted>(_onTaskDeleted);
  }

  Future<void> _onStarted(
    TodayTasksStarted event,
    Emitter<TodayTasksState> emit,
  ) async {
    await _loadTasks(emit);
  }

  Future<void> _onRefreshed(
    TodayTasksRefreshed event,
    Emitter<TodayTasksState> emit,
  ) async {
    await _loadTasks(emit);
  }

  Future<void> _onTaskAdded(
    TodayTaskAdded event,
    Emitter<TodayTasksState> emit,
  ) async {
    if (event.title.trim().isEmpty) {
      emit(
        state.copyWith(
          status: TodayTasksStatus.failure,
          errorMessage: 'Title cannot be empty.',
        ),
      );
      return;
    }
    try {
      emit(state.copyWith(status: TodayTasksStatus.loading));
      await _addTaskForToday(AddTaskForTodayParams(event.title.trim()));
      await _loadTasks(emit);
    } catch (_) {
      emit(
        state.copyWith(
          status: TodayTasksStatus.failure,
          errorMessage: 'Failed to add task.',
        ),
      );
    }
  }

  Future<void> _onTaskCompleted(
    TodayTaskCompleted event,
    Emitter<TodayTasksState> emit,
  ) async {
    try {
      emit(state.copyWith(status: TodayTasksStatus.loading));

      await _completeTask(
        CompleteTaskParams(
          taskId: event.taskId,
          completedAt: DateTime.now().toUtc(),
        ),
      );

      await _loadTasks(emit);
    } catch (_) {
      emit(
        state.copyWith(
          status: TodayTasksStatus.failure,
          errorMessage: 'Failed to complete task.',
        ),
      );
    }
  }

  Future<void> _onTaskUncompleted(
    TodayTaskUncompleted event,
    Emitter<TodayTasksState> emit,
  ) async {
    try {
      emit(state.copyWith(status: TodayTasksStatus.loading));
      await _uncompleteTask(UncompleteTaskParams(event.taskId));
      await _loadTasks(emit);
    } catch (_) {
      emit(
        state.copyWith(
          status: TodayTasksStatus.failure,
          errorMessage: 'Failed to mark task incomplete.',
        ),
      );
    }
  }

  Future<void> _onTaskTitleUpdated(
    TodayTaskTitleUpdated event,
    Emitter<TodayTasksState> emit,
  ) async {
    if (event.newTitle.trim().isEmpty) return;
    try {
      emit(state.copyWith(status: TodayTasksStatus.loading));
      await _updateTaskTitle(
        UpdateTaskTitleParams(
          taskId: event.taskId,
          newTitle: event.newTitle.trim(),
        ),
      );
      await _loadTasks(emit);
    } catch (_) {
      emit(
        state.copyWith(
          status: TodayTasksStatus.failure,
          errorMessage: 'Failed to update task.',
        ),
      );
    }
  }

  Future<void> _onTaskDeleted(
    TodayTaskDeleted event,
    Emitter<TodayTasksState> emit,
  ) async {
    try {
      emit(state.copyWith(status: TodayTasksStatus.loading));
      await _deleteTask(DeleteTaskParams(event.taskId));
      await _loadTasks(emit);
    } catch (_) {
      emit(
        state.copyWith(
          status: TodayTasksStatus.failure,
          errorMessage: 'Failed to delete task.',
        ),
      );
    }
  }

  Future<void> _loadTasks(Emitter<TodayTasksState> emit) async {
    try {
      emit(
        state.copyWith(status: TodayTasksStatus.loading, errorMessage: null),
      );
      final tasks = await _getTodayTasks(const NoParams());
      emit(state.copyWith(status: TodayTasksStatus.success, tasks: tasks));
    } catch (_) {
      emit(
        state.copyWith(
          status: TodayTasksStatus.failure,
          errorMessage: 'Failed to load today\'s tasks.',
        ),
      );
    }
  }
}
