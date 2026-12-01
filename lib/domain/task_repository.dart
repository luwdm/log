import 'package:work_log/database/daos/task_dao.dart';
import 'package:work_log/database/database.dart';
import 'package:work_log/domain/models/task.dart';

class const TaskRepository(final TaskDao _taskDao) {
  /// Watches the open tasks, the most important one first.
  Stream<List<Task>> watchOpenTasks() =>
      _taskDao.watchOpen().map((rows) => rows.map(_toTask).toList());

  /// Watches the completed tasks, the most recently completed one first.
  Stream<List<Task>> watchCompletedTasks() =>
      _taskDao.watchCompleted().map((rows) => rows.map(_toTask).toList());

  /// Adds an open task below all other open tasks.
  Future<void> add(String title) => _taskDao.insertOpen(title);

  /// Marks the task as completed at [completedAt], or now if it is not given.
  Future<void> complete(int id, {DateTime? completedAt}) =>
      _taskDao.complete(id, completedAt ?? DateTime.now());

  /// Opens a completed task again below all other open tasks.
  Future<void> reopen(int id) => _taskDao.reopen(id);

  /// Prioritizes the open tasks in the order of [ids], the most important
  /// one first.
  Future<void> prioritize(List<int> ids) => _taskDao.reorder(ids);

  Future<void> delete(int id) => _taskDao.remove(id);

  static Task _toTask(TaskTableData row) =>
      Task(id: row.id, title: row.title, completedAt: row.completedAt);
}
