import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:todo/features/todo/domain/repositories/task_repository.dart';
import 'package:todo/features/todo/domain/usecases/promote_tomorrow_tasks_to_today.dart';

class _MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late _MockTaskRepository repository;
  late PromoteTomorrowTasksToToday usecase;

  setUp(() {
    repository = _MockTaskRepository();
    usecase = PromoteTomorrowTasksToToday(repository);
  });

  test('calls repository promoteTomorrowTasksToToday with given time', () async {
    final now = DateTime(2024, 1, 2, 0, 5);

    when(() => repository.promoteTomorrowTasksToToday(any()))
        .thenAnswer((_) async {});

    await usecase(PromoteTasksParams(now));

    verify(() => repository.promoteTomorrowTasksToToday(now)).called(1);
  });

  test('propagates exceptions from repository', () async {
    when(() => repository.promoteTomorrowTasksToToday(any()))
        .thenThrow(Exception('failure'));

    expect(
      () => usecase(PromoteTasksParams(DateTime(2024, 1, 1))),
      throwsA(isA<Exception>()),
    );
  });
}
