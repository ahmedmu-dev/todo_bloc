import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:todo/core/usecases/usecase.dart';
import 'package:todo/features/todo/domain/entities/task.dart';
import 'package:todo/features/todo/domain/repositories/task_repository.dart';
import 'package:todo/features/todo/domain/usecases/get_today_tasks.dart';

class _MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late _MockTaskRepository repository;
  late GetTodayTasks usecase;

  setUp(() {
    repository = _MockTaskRepository();
    usecase = GetTodayTasks(repository);
  });

  test('returns list of today tasks on success', () async {
    final tasks = [
      Task(
        id: '1',
        title: 'Test',
        isCompleted: false,
        day: TaskDay.today,
        createdAt: DateTime(2024, 1, 1),
      ),
    ];

    when(() => repository.getTodayTasks())
        .thenAnswer((_) async => tasks);

    final result = await usecase(const NoParams());

    expect(result, tasks);
    verify(() => repository.getTodayTasks()).called(1);
  });

  test('propagates exceptions from repository', () async {
    when(() => repository.getTodayTasks())
        .thenThrow(Exception('failure'));

    expect(
      () => usecase(const NoParams()),
      throwsA(isA<Exception>()),
    );
  });
}

