import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:work_log/database/daos/task_dao.dart';
import 'package:work_log/database/database.dart';
import 'package:work_log/domain/models/task.dart';
import 'package:work_log/domain/task_repository.dart';

void main() {
  late Database database;
  late TaskRepository repository;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() {
    database = Database(NativeDatabase.memory());
    repository = TaskRepository(TaskDao(database));
  });

  tearDown(() => database.close());

  Future<List<String>> openTitles() async => [
    for (final task in await repository.watchOpenTasks().first) task.title,
  ];

  group('TaskRepository', () {
    test('adds new tasks below the existing open tasks', () async {
      await repository.add('A');
      await repository.add('B');
      await repository.add('C');

      expect(await openTitles(), ['A', 'B', 'C']);
    });

    test('prioritizes the open tasks in the given order', () async {
      await repository.add('A');
      await repository.add('B');
      await repository.add('C');

      await repository.prioritize([3, 1, 2]);

      expect(await openTitles(), ['C', 'A', 'B']);
    });

    test('completes a task with the completion date', () async {
      await repository.add('A');
      await repository.add('B');
      final completedAt = DateTime(2026, 12, 1, 10, 30);

      await repository.complete(1, completedAt: completedAt);

      expect(await openTitles(), ['B']);
      expect(await repository.watchCompletedTasks().first, [
        Task(id: 1, title: 'A', completedAt: completedAt),
      ]);
    });

    test('sorts completed tasks by completion date, latest first', () async {
      await repository.add('A');
      await repository.add('B');
      await repository.complete(1, completedAt: DateTime(2026, 11, 30));
      await repository.complete(2, completedAt: DateTime(2026, 12));

      final completed = await repository.watchCompletedTasks().first;

      expect(completed.map((task) => task.title), ['B', 'A']);
    });

    test('reopens a task below the other open tasks', () async {
      await repository.add('A');
      await repository.add('B');
      await repository.complete(1);

      await repository.reopen(1);

      expect(await openTitles(), ['B', 'A']);
      expect(await repository.watchCompletedTasks().first, isEmpty);
    });

    test('deletes a task', () async {
      await repository.add('A');

      await repository.delete(1);

      expect(await openTitles(), isEmpty);
    });
  });
}
