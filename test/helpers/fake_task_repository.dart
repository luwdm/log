import 'dart:async';

import 'package:work_log/domain/models/task.dart';
import 'package:work_log/domain/task_repository.dart';

/// An in-memory [TaskRepository] for testing the presentation layer.
class FakeTaskRepository implements TaskRepository {
  new([Iterable<Task> tasks = const []]) {
    this.tasks.addAll(tasks);
  }

  /// All tasks, open tasks in the order of their priority.
  final List<Task> tasks = [];
  final _changes = StreamController<void>.broadcast(sync: true);
  var _nextId = 100;

  List<Task> get openTasks => tasks.where((t) => !t.isCompleted).toList();

  List<Task> get completedTasks =>
      tasks.where((t) => t.isCompleted).toList()
        ..sort((a, b) => b.completedAt!.compareTo(a.completedAt!));

  Stream<List<Task>> _watch(List<Task> Function() select) {
    StreamSubscription<void>? subscription;
    late final StreamController<List<Task>> controller;
    controller = StreamController(
      onListen: () {
        controller.add(select());
        subscription = _changes.stream.listen((_) => controller.add(select()));
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  void _replace(int id, Task Function(Task task) update) {
    final index = tasks.indexWhere((t) => t.id == id);
    tasks[index] = update(tasks[index]);
  }

  @override
  Stream<List<Task>> watchOpenTasks() => _watch(() => openTasks);

  @override
  Stream<List<Task>> watchCompletedTasks() => _watch(() => completedTasks);

  @override
  Future<void> add(String title) async {
    tasks.add(Task(id: _nextId++, title: title));
    _changes.add(null);
  }

  @override
  Future<void> complete(int id, {DateTime? completedAt}) async {
    _replace(
      id,
      (t) => Task(
        id: t.id,
        title: t.title,
        completedAt: completedAt ?? DateTime(2026, 12),
      ),
    );
    _changes.add(null);
  }

  @override
  Future<void> reopen(int id) async {
    final task = tasks.firstWhere((t) => t.id == id);
    tasks
      ..remove(task)
      ..add(Task(id: task.id, title: task.title));
    _changes.add(null);
  }

  @override
  Future<void> prioritize(List<int> ids) async {
    final open = {for (final t in openTasks) t.id: t};
    final completed = completedTasks;
    tasks
      ..clear()
      ..addAll([for (final id in ids) open[id]!])
      ..addAll(completed);
    _changes.add(null);
  }

  @override
  Future<void> delete(int id) async {
    tasks.removeWhere((t) => t.id == id);
    _changes.add(null);
  }
}
