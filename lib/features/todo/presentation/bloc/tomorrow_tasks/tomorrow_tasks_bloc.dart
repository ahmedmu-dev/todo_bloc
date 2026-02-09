import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/task.dart';
import '../../../domain/usecases/add_task_for_tomorrow.dart';
import '../../../domain/usecases/delete_task.dart';
import '../../../domain/usecases/get_tomorrow_tasks.dart';
import '../../../domain/usecases/update_task_title.dart';
import '../../../../../core/usecases/usecase.dart';

part 'tomorrow_tasks_event.dart';
part 'tomorrow_tasks_state.dart';

class TomorrowTasksBloc extends Bloc<TomorrowTasksEvent, TomorrowTasksState> {
  final GetTomorrowTasks _getTomorrowTasks;
  final AddTaskForTomorrow _addTaskForTomorrow;
  final UpdateTaskTitle _updateTaskTitle;
  final DeleteTask _deleteTask;

  TomorrowTasksBloc({
    required GetTomorrowTasks getTomorrowTasks,
    required AddTaskForTomorrow addTaskForTomorrow,
    required UpdateTaskTitle updateTaskTitle,
    required DeleteTask deleteTask,
  }) : _getTomorrowTasks = getTomorrowTasks,
       _addTaskForTomorrow = addTaskForTomorrow,
       _updateTaskTitle = updateTaskTitle,
       _deleteTask = deleteTask,
       super(const TomorrowTasksState()) {
    on<TomorrowTasksStarted>(_onStarted);
    on<TomorrowTasksRefreshed>(_onRefreshed);
    on<TomorrowTaskAdded>(_onTaskAdded);
    on<TomorrowTaskTitleUpdated>(_onTaskTitleUpdated);
    on<TomorrowTaskDeleted>(_onTaskDeleted);
  }

  Future<void> _onStarted(
    TomorrowTasksStarted event,
    Emitter<TomorrowTasksState> emit,
  ) async {
    await _loadTasks(emit);
  }

  Future<void> _onRefreshed(
    TomorrowTasksRefreshed event,
    Emitter<TomorrowTasksState> emit,
  ) async {
    await _loadTasks(emit);
  }

  Future<void> _onTaskAdded(
    TomorrowTaskAdded event,
    Emitter<TomorrowTasksState> emit,
  ) async {
    if (event.title.trim().isEmpty) {
      emit(
        state.copyWith(
          status: TomorrowTasksStatus.failure,
          errorMessage: 'Title cannot be empty.',
        ),
      );
      return;
    }

    try {
      emit(state.copyWith(status: TomorrowTasksStatus.loading));

      await _addTaskForTomorrow(AddTaskForTomorrowParams(event.title.trim()));

      await _loadTasks(emit);
    } catch (_) {
      emit(
        state.copyWith(
          status: TomorrowTasksStatus.failure,
          errorMessage: 'Failed to add task.',
        ),
      );
    }
  }

  Future<void> _onTaskTitleUpdated(
    TomorrowTaskTitleUpdated event,
    Emitter<TomorrowTasksState> emit,
  ) async {
    if (event.newTitle.trim().isEmpty) return;
    try {
      emit(state.copyWith(status: TomorrowTasksStatus.loading));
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
          status: TomorrowTasksStatus.failure,
          errorMessage: 'Failed to update task.',
        ),
      );
    }
  }

  Future<void> _onTaskDeleted(
    TomorrowTaskDeleted event,
    Emitter<TomorrowTasksState> emit,
  ) async {
    try {
      emit(state.copyWith(status: TomorrowTasksStatus.loading));
      await _deleteTask(DeleteTaskParams(event.taskId));
      await _loadTasks(emit);
    } catch (_) {
      emit(
        state.copyWith(
          status: TomorrowTasksStatus.failure,
          errorMessage: 'Failed to delete task.',
        ),
      );
    }
  }

  Future<void> _loadTasks(Emitter<TomorrowTasksState> emit) async {
    try {
      emit(
        state.copyWith(status: TomorrowTasksStatus.loading, errorMessage: null),
      );
      final tasks = await _getTomorrowTasks(const NoParams());
      emit(state.copyWith(status: TomorrowTasksStatus.success, tasks: tasks));
    } catch (_) {
      emit(
        state.copyWith(
          status: TomorrowTasksStatus.failure,
          errorMessage: 'Failed to load tomorrow\'s tasks.',
        ),
      );
    }
  }
}
