import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:todo/features/todo/domain/entities/task.dart';
import 'package:todo/features/todo/domain/repositories/task_repository.dart';
import 'package:todo/features/todo/domain/usecases/complete_task.dart';

class _MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late _MockTaskRepository repository;
  late CompleteTask usecase;

  setUp(() {
    repository = _MockTaskRepository();
    usecase = CompleteTask(repository);
  });

  test('returns completed task on success', () async {
    const taskId = '1';
    final completedAt = DateTime(2024, 1, 2, 12, 0);
    final completed = Task(
      id: taskId,
      title: 'Done',
      isCompleted: true,
      day: TaskDay.today,
      createdAt: DateTime(2024, 1, 1),
      completedAt: completedAt,
    );

    when(() => repository.completeTask(taskId, completedAt))
        .thenAnswer((_) async => completed);

    final result = await usecase(
      CompleteTaskParams(taskId: taskId, completedAt: completedAt),
    );

    expect(result, completed);
    verify(() => repository.completeTask(taskId, completedAt)).called(1);
  });

  test('propagates exceptions from repository', () async {
    when(() => repository.completeTask(any(), any()))
        .thenThrow(Exception('failure'));

    expect(
      () => usecase(
        CompleteTaskParams(
          taskId: '1',
          completedAt: DateTime(2024, 1, 1),
        ),
      ),
      throwsA(isA<Exception>()),
    );
  });
}
