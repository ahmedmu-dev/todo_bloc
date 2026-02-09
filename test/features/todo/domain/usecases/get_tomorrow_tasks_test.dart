import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:todo/core/usecases/usecase.dart';
import 'package:todo/features/todo/domain/entities/task.dart';
import 'package:todo/features/todo/domain/repositories/task_repository.dart';
import 'package:todo/features/todo/domain/usecases/get_tomorrow_tasks.dart';

class _MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late _MockTaskRepository repository;
  late GetTomorrowTasks usecase;

  setUp(() {
    repository = _MockTaskRepository();
    usecase = GetTomorrowTasks(repository);
  });

  test('returns list of tomorrow tasks on success', () async {
    final tasks = [
      Task(
        id: '1',
        title: 'Tomorrow task',
        isCompleted: false,
        day: TaskDay.tomorrow,
        createdAt: DateTime(2024, 1, 1),
      ),
    ];

    when(() => repository.getTomorrowTasks())
        .thenAnswer((_) async => tasks);

    final result = await usecase(const NoParams());

    expect(result, tasks);
    verify(() => repository.getTomorrowTasks()).called(1);
  });

  test('propagates exceptions from repository', () async {
    when(() => repository.getTomorrowTasks())
        .thenThrow(Exception('failure'));

    expect(
      () => usecase(const NoParams()),
      throwsA(isA<Exception>()),
    );
  });
}
