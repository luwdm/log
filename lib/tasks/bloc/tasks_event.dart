part of 'tasks_bloc.dart';

sealed class const TasksEvent() with Equatable {
  @override
  List<Object?> get props => [];
}

final class const TasksSubscriptionRequested() extends TasksEvent;

final class const TaskAdded(final String title) extends TasksEvent {
  @override
  List<Object?> get props => [title];
}

/// Completes an open task or opens a completed task again.
final class const TaskCompletionToggled(final Task task) extends TasksEvent {
  @override
  List<Object?> get props => [task];
}

/// Moves the open task at [oldIndex] to [newIndex]. Index 0 is the most
/// important task.
final class const TaskPrioritized({
  required final int oldIndex,
  required final int newIndex,
}) extends TasksEvent {
  @override
  List<Object?> get props => [oldIndex, newIndex];
}

final class const TaskDeleted(final Task task) extends TasksEvent {
  @override
  List<Object?> get props => [task];
}
