import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:work_log/domain/models/task.dart';
import 'package:work_log/domain/task_repository.dart';

part 'tasks_event.dart';
part 'tasks_state.dart';

class TasksBloc(final TaskRepository _taskRepository)
    extends Bloc<TasksEvent, TasksState> {
  this : super(const TasksState()) {
    on<TasksSubscriptionRequested>(_onSubscriptionRequested);
    on<TaskAdded>(_onTaskAdded);
    on<TaskCompletionToggled>(_onCompletionToggled);
    on<TaskPrioritized>(_onTaskPrioritized);
    on<TaskDeleted>(_onTaskDeleted);
  }

  Future<void> _onSubscriptionRequested(
    TasksSubscriptionRequested event,
    Emitter<TasksState> emit,
  ) async {
    TasksState onError(Object error, StackTrace stackTrace) {
      addError(error, stackTrace);
      return state.copyWith(status: TasksStatus.failure);
    }

    await Future.wait([
      emit.forEach(
        _taskRepository.watchOpenTasks(),
        onData: (tasks) =>
            state.copyWith(status: TasksStatus.success, openTasks: tasks),
        onError: onError,
      ),
      emit.forEach(
        _taskRepository.watchCompletedTasks(),
        onData: (tasks) => state.copyWith(completedTasks: tasks),
        onError: onError,
      ),
    ]);
  }

  Future<void> _onTaskAdded(TaskAdded event, Emitter<TasksState> emit) async {
    final title = event.title.trim();
    if (title.isEmpty) return;
    await _guard(emit, () => _taskRepository.add(title));
  }

  Future<void> _onCompletionToggled(
    TaskCompletionToggled event,
    Emitter<TasksState> emit,
  ) async {
    final task = event.task;
    await _guard(
      emit,
      () => task.isCompleted
          ? _taskRepository.reopen(task.id)
          : _taskRepository.complete(task.id),
    );
  }

  Future<void> _onTaskPrioritized(
    TaskPrioritized event,
    Emitter<TasksState> emit,
  ) async {
    if (event.oldIndex == event.newIndex) return;
    final openTasks = [...state.openTasks];
    final task = openTasks.removeAt(event.oldIndex);
    openTasks.insert(event.newIndex, task);

    // Show the new order right away instead of waiting for the database.
    emit(state.copyWith(openTasks: openTasks));
    await _guard(
      emit,
      () => _taskRepository.prioritize([for (final t in openTasks) t.id]),
    );
  }

  Future<void> _onTaskDeleted(
    TaskDeleted event,
    Emitter<TasksState> emit,
  ) async {
    await _guard(emit, () => _taskRepository.delete(event.task.id));
  }

  Future<void> _guard(
    Emitter<TasksState> emit,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } on Exception catch (e, stackTrace) {
      addError(e, stackTrace);
      emit(state.copyWith(status: TasksStatus.failure));
    }
  }
}
