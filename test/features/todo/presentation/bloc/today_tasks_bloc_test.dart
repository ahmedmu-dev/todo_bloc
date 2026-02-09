import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:todo/core/usecases/usecase.dart';
import 'package:todo/features/todo/domain/entities/task.dart';
import 'package:todo/features/todo/domain/usecases/add_task_for_today.dart';
import 'package:todo/features/todo/domain/usecases/complete_task.dart';
import 'package:todo/features/todo/domain/usecases/delete_task.dart';
import 'package:todo/features/todo/domain/usecases/get_today_tasks.dart';
import 'package:todo/features/todo/domain/usecases/uncomplete_task.dart';
import 'package:todo/features/todo/domain/usecases/update_task_title.dart';
import 'package:todo/features/todo/presentation/bloc/today_tasks/today_tasks_bloc.dart';

class _MockGetTodayTasks extends Mock implements GetTodayTasks {}

class _MockAddTaskForToday extends Mock implements AddTaskForToday {}

class _MockCompleteTask extends Mock implements CompleteTask {}

class _MockUncompleteTask extends Mock implements UncompleteTask {}

class _MockUpdateTaskTitle extends Mock implements UpdateTaskTitle {}

class _MockDeleteTask extends Mock implements DeleteTask {}

void main() {
  late _MockGetTodayTasks getTodayTasks;
  late _MockAddTaskForToday addTaskForToday;
  late _MockCompleteTask completeTask;
  late _MockUncompleteTask uncompleteTask;
  late _MockUpdateTaskTitle updateTaskTitle;
  late _MockDeleteTask deleteTask;

  setUp(() {
    getTodayTasks = _MockGetTodayTasks();
    addTaskForToday = _MockAddTaskForToday();
    completeTask = _MockCompleteTask();
    uncompleteTask = _MockUncompleteTask();
    updateTaskTitle = _MockUpdateTaskTitle();
    deleteTask = _MockDeleteTask();
  });

  final sampleTasks = [
    Task(
      id: '1',
      title: 'Task 1',
      isCompleted: false,
      day: TaskDay.today,
      createdAt: DateTime(2024, 1, 1),
    ),
  ];

  blocTest<TodayTasksBloc, TodayTasksState>(
    'emits loading then success on TodayTasksStarted',
    build: () {
      when(() => getTodayTasks(const NoParams()))
          .thenAnswer((_) async => sampleTasks);
      return TodayTasksBloc(
        getTodayTasks: getTodayTasks,
        addTaskForToday: addTaskForToday,
        completeTask: completeTask,
        uncompleteTask: uncompleteTask,
        updateTaskTitle: updateTaskTitle,
        deleteTask: deleteTask,
      );
    },
    act: (bloc) => bloc.add(const TodayTasksStarted()),
    expect: () => [
      const TodayTasksState(
        status: TodayTasksStatus.loading,
      ),
      TodayTasksState(
        status: TodayTasksStatus.success,
        tasks: sampleTasks,
      ),
    ],
  );

  blocTest<TodayTasksBloc, TodayTasksState>(
    'emits failure when loading tasks throws',
    build: () {
      when(() => getTodayTasks(const NoParams()))
          .thenThrow(Exception('failure'));
      return TodayTasksBloc(
        getTodayTasks: getTodayTasks,
        addTaskForToday: addTaskForToday,
        completeTask: completeTask,
        uncompleteTask: uncompleteTask,
        updateTaskTitle: updateTaskTitle,
        deleteTask: deleteTask,
      );
    },
    act: (bloc) => bloc.add(const TodayTasksStarted()),
    expect: () => [
      const TodayTasksState(
        status: TodayTasksStatus.loading,
      ),
      const TodayTasksState(
        status: TodayTasksStatus.failure,
        errorMessage: 'Failed to load today\'s tasks.',
      ),
    ],
  );

  blocTest<TodayTasksBloc, TodayTasksState>(
    'emits loading then success on TodayTasksRefreshed',
    build: () {
      when(() => getTodayTasks(const NoParams()))
          .thenAnswer((_) async => sampleTasks);
      return TodayTasksBloc(
        getTodayTasks: getTodayTasks,
        addTaskForToday: addTaskForToday,
        completeTask: completeTask,
        uncompleteTask: uncompleteTask,
        updateTaskTitle: updateTaskTitle,
        deleteTask: deleteTask,
      );
    },
    act: (bloc) => bloc.add(const TodayTasksRefreshed()),
    expect: () => [
      const TodayTasksState(status: TodayTasksStatus.loading),
      TodayTasksState(
        status: TodayTasksStatus.success,
        tasks: sampleTasks,
      ),
    ],
  );

  blocTest<TodayTasksBloc, TodayTasksState>(
    'emits loading then success after TodayTaskCompleted',
    build: () {
      when(() => completeTask(any())).thenAnswer((_) async => sampleTasks.first);
      when(() => getTodayTasks(const NoParams()))
          .thenAnswer((_) async => sampleTasks);
      return TodayTasksBloc(
        getTodayTasks: getTodayTasks,
        addTaskForToday: addTaskForToday,
        completeTask: completeTask,
        uncompleteTask: uncompleteTask,
        updateTaskTitle: updateTaskTitle,
        deleteTask: deleteTask,
      );
    },
    act: (bloc) => bloc.add(const TodayTaskCompleted('1')),
    expect: () => [
      const TodayTasksState(status: TodayTasksStatus.loading),
      const TodayTasksState(status: TodayTasksStatus.loading),
      TodayTasksState(
        status: TodayTasksStatus.success,
        tasks: sampleTasks,
      ),
    ],
  );

  blocTest<TodayTasksBloc, TodayTasksState>(
    'emits failure when completeTask throws',
    build: () {
      when(() => completeTask(any())).thenThrow(Exception('failure'));
      return TodayTasksBloc(
        getTodayTasks: getTodayTasks,
        addTaskForToday: addTaskForToday,
        completeTask: completeTask,
        uncompleteTask: uncompleteTask,
        updateTaskTitle: updateTaskTitle,
        deleteTask: deleteTask,
      );
    },
    act: (bloc) => bloc.add(const TodayTaskCompleted('1')),
    expect: () => [
      const TodayTasksState(status: TodayTasksStatus.loading),
      const TodayTasksState(
        status: TodayTasksStatus.failure,
        errorMessage: 'Failed to complete task.',
      ),
    ],
  );
}

