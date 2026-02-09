import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:todo/core/usecases/usecase.dart';
import 'package:todo/features/todo/domain/entities/task.dart';
import 'package:todo/features/todo/domain/usecases/add_task_for_tomorrow.dart';
import 'package:todo/features/todo/domain/usecases/delete_task.dart';
import 'package:todo/features/todo/domain/usecases/get_tomorrow_tasks.dart';
import 'package:todo/features/todo/domain/usecases/update_task_title.dart';
import 'package:todo/features/todo/presentation/bloc/tomorrow_tasks/tomorrow_tasks_bloc.dart';

class _MockGetTomorrowTasks extends Mock implements GetTomorrowTasks {}

class _MockAddTaskForTomorrow extends Mock implements AddTaskForTomorrow {}

class _MockUpdateTaskTitle extends Mock implements UpdateTaskTitle {}

class _MockDeleteTask extends Mock implements DeleteTask {}

void main() {
  late _MockGetTomorrowTasks getTomorrowTasks;
  late _MockAddTaskForTomorrow addTaskForTomorrow;
  late _MockUpdateTaskTitle updateTaskTitle;
  late _MockDeleteTask deleteTask;

  setUp(() {
    getTomorrowTasks = _MockGetTomorrowTasks();
    addTaskForTomorrow = _MockAddTaskForTomorrow();
    updateTaskTitle = _MockUpdateTaskTitle();
    deleteTask = _MockDeleteTask();
  });

  final sampleTasks = [
    Task(
      id: '1',
      title: 'Tomorrow task',
      isCompleted: false,
      day: TaskDay.tomorrow,
      createdAt: DateTime(2024, 1, 1),
    ),
  ];

  blocTest<TomorrowTasksBloc, TomorrowTasksState>(
    'emits loading then success on TomorrowTasksStarted',
    build: () {
      when(() => getTomorrowTasks(const NoParams()))
          .thenAnswer((_) async => sampleTasks);
      return TomorrowTasksBloc(
        getTomorrowTasks: getTomorrowTasks,
        addTaskForTomorrow: addTaskForTomorrow,
        updateTaskTitle: updateTaskTitle,
        deleteTask: deleteTask,
      );
    },
    act: (bloc) => bloc.add(const TomorrowTasksStarted()),
    expect: () => [
      const TomorrowTasksState(status: TomorrowTasksStatus.loading),
      TomorrowTasksState(
        status: TomorrowTasksStatus.success,
        tasks: sampleTasks,
      ),
    ],
  );

  blocTest<TomorrowTasksBloc, TomorrowTasksState>(
    'emits failure when loading tasks throws',
    build: () {
      when(() => getTomorrowTasks(const NoParams()))
          .thenThrow(Exception('failure'));
      return TomorrowTasksBloc(
        getTomorrowTasks: getTomorrowTasks,
        addTaskForTomorrow: addTaskForTomorrow,
        updateTaskTitle: updateTaskTitle,
        deleteTask: deleteTask,
      );
    },
    act: (bloc) => bloc.add(const TomorrowTasksStarted()),
    expect: () => [
      const TomorrowTasksState(status: TomorrowTasksStatus.loading),
      const TomorrowTasksState(
        status: TomorrowTasksStatus.failure,
        errorMessage: 'Failed to load tomorrow\'s tasks.',
      ),
    ],
  );

  blocTest<TomorrowTasksBloc, TomorrowTasksState>(
    'emits failure when title is empty on TomorrowTaskAdded',
    build: () {
      when(() => getTomorrowTasks(const NoParams()))
          .thenAnswer((_) async => []);
      return TomorrowTasksBloc(
        getTomorrowTasks: getTomorrowTasks,
        addTaskForTomorrow: addTaskForTomorrow,
        updateTaskTitle: updateTaskTitle,
        deleteTask: deleteTask,
      );
    },
    act: (bloc) => bloc.add(const TomorrowTaskAdded('   ')),
    expect: () => [
      const TomorrowTasksState(
        status: TomorrowTasksStatus.failure,
        errorMessage: 'Title cannot be empty.',
      ),
    ],
  );

  blocTest<TomorrowTasksBloc, TomorrowTasksState>(
    'emits loading then success on TomorrowTaskAdded',
    build: () {
      when(() => addTaskForTomorrow(any())).thenAnswer((_) async => sampleTasks.first);
      when(() => getTomorrowTasks(const NoParams()))
          .thenAnswer((_) async => sampleTasks);
      return TomorrowTasksBloc(
        getTomorrowTasks: getTomorrowTasks,
        addTaskForTomorrow: addTaskForTomorrow,
        updateTaskTitle: updateTaskTitle,
        deleteTask: deleteTask,
      );
    },
    act: (bloc) => bloc.add(const TomorrowTaskAdded('New task')),
    expect: () => [
      const TomorrowTasksState(status: TomorrowTasksStatus.loading),
      const TomorrowTasksState(status: TomorrowTasksStatus.loading),
      TomorrowTasksState(
        status: TomorrowTasksStatus.success,
        tasks: sampleTasks,
      ),
    ],
  );

  blocTest<TomorrowTasksBloc, TomorrowTasksState>(
    'emits failure when addTaskForTomorrow throws',
    build: () {
      when(() => addTaskForTomorrow(any())).thenThrow(Exception('failure'));
      return TomorrowTasksBloc(
        getTomorrowTasks: getTomorrowTasks,
        addTaskForTomorrow: addTaskForTomorrow,
        updateTaskTitle: updateTaskTitle,
        deleteTask: deleteTask,
      );
    },
    act: (bloc) => bloc.add(const TomorrowTaskAdded('New task')),
    expect: () => [
      const TomorrowTasksState(status: TomorrowTasksStatus.loading),
      const TomorrowTasksState(
        status: TomorrowTasksStatus.failure,
        errorMessage: 'Failed to add task.',
      ),
    ],
  );
}
