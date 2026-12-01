import 'package:drift/drift.dart';

/// A task of the work log.
class TaskTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1)();

  /// The priority of an open task. Lower positions are more important.
  IntColumn get position => integer()();

  /// When the task was completed, or null if the task is still open.
  DateTimeColumn get completedAt => dateTime().nullable()();
}
