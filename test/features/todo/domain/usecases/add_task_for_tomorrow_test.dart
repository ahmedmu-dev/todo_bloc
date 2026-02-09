import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:todo/features/todo/domain/entities/task.dart';
import 'package:todo/features/todo/domain/repositories/task_repository.dart';
import 'package:todo/features/todo/domain/usecases/add_task_for_tomorrow.dart';

class _MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late _MockTaskRepository repository;
  late AddTaskForTomorrow usecase;

  setUp(() {
    repository = _MockTaskRepository();
    usecase = AddTaskForTomorrow(repository);
  });

  test('returns created task on success', () async {
    const title = 'New task';
    final created = Task(
      id: '1',
      title: title,
      isCompleted: false,
      day: TaskDay.tomorrow,
      createdAt: DateTime(2024, 1, 1),
    );

    when(() => repository.addTaskForTomorrow(title))
        .thenAnswer((_) async => created);

    final result = await usecase(const AddTaskForTomorrowParams(title));

    expect(result, created);
    verify(() => repository.addTaskForTomorrow(title)).called(1);
  });

  test('propagates exceptions from repository', () async {
    when(() => repository.addTaskForTomorrow(any()))
        .thenThrow(Exception('failure'));

    expect(
      () => usecase(const AddTaskForTomorrowParams('title')),
      throwsA(isA<Exception>()),
    );
  });
}
