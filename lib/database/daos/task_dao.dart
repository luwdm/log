import 'package:drift/drift.dart';
import 'package:work_log/database/database.dart';
import 'package:work_log/database/tables/task_table.dart';

part 'task_dao.g.dart';

@DriftAccessor(tables: [TaskTable])
class TaskDao(super.attachedDatabase)
    extends DatabaseAccessor<Database>
    with _$TaskDaoMixin {
  /// Watches the open tasks, the most important one first.
  Stream<List<TaskTableData>> watchOpen() {
    final query = select(taskTable)
      ..where((t) => t.completedAt.isNull())
      ..orderBy([(t) => .asc(t.position), (t) => .asc(t.id)]);
    return query.watch();
  }

  /// Watches the completed tasks, the most recently completed one first.
  Stream<List<TaskTableData>> watchCompleted() {
    final query = select(taskTable)
      ..where((t) => t.completedAt.isNotNull())
      ..orderBy([(t) => .desc(t.completedAt), (t) => .desc(t.id)]);
    return query.watch();
  }

  /// Adds an open task with the lowest priority.
  Future<void> insertOpen(String title) {
    return transaction(() async {
      await into(taskTable).insert(
        TaskTableCompanion.insert(
          title: title,
          position: await _nextPosition(),
        ),
      );
    });
  }

  Future<void> complete(int id, DateTime completedAt) async {
    await (update(taskTable)..where((t) => t.id.equals(id))).write(
      TaskTableCompanion(completedAt: Value(completedAt)),
    );
  }

  /// Opens a completed task again with the lowest priority.
  Future<void> reopen(int id) {
    return transaction(() async {
      final position = await _nextPosition();
      await (update(taskTable)..where((t) => t.id.equals(id))).write(
        TaskTableCompanion(
          completedAt: const Value(null),
          position: Value(position),
        ),
      );
    });
  }

  /// Sets the priority of the tasks to the order of [ids].
  Future<void> reorder(List<int> ids) {
    return batch((batch) {
      for (final (position, id) in ids.indexed) {
        batch.update(
          taskTable,
          TaskTableCompanion(position: Value(position)),
          where: (t) => t.id.equals(id),
        );
      }
    });
  }

  Future<void> remove(int id) async {
    await (delete(taskTable)..where((t) => t.id.equals(id))).go();
  }

  Future<int> _nextPosition() async {
    final maxPosition = taskTable.position.max();
    final query = selectOnly(taskTable)
      ..addColumns([maxPosition])
      ..where(taskTable.completedAt.isNull());
    final max = await query.map((row) => row.read(maxPosition)).getSingle();
    return max == null ? 0 : max + 1;
  }
}
