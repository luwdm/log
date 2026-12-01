part of 'tasks_bloc.dart';

enum TasksStatus { loading, success, failure }

class const TasksState({
  final TasksStatus status = .loading,

  /// The open tasks, the most important one first.
  final List<Task> openTasks = const [],

  /// The completed tasks, the most recently completed one first.
  final List<Task> completedTasks = const [],
}) with Equatable {
  TasksState copyWith({
    TasksStatus? status,
    List<Task>? openTasks,
    List<Task>? completedTasks,
  }) {
    return TasksState(
      status: status ?? this.status,
      openTasks: openTasks ?? this.openTasks,
      completedTasks: completedTasks ?? this.completedTasks,
    );
  }

  @override
  List<Object?> get props => [status, openTasks, completedTasks];
}
