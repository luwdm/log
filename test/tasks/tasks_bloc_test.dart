import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:work_log/domain/models/task.dart';
import 'package:work_log/tasks/bloc/tasks_bloc.dart';

import '../helpers/fake_task_repository.dart';

void main() {
  const a = Task(id: 1, title: 'A');
  const b = Task(id: 2, title: 'B');
  const c = Task(id: 3, title: 'C');
  final done = Task(id: 4, title: 'Done', completedAt: DateTime(2026, 11, 30));

  late FakeTaskRepository repository;

  setUp(() => repository = FakeTaskRepository([a, b, c, done]));

  TasksBloc buildSubscribed() =>
      TasksBloc(repository)..add(const TasksSubscriptionRequested());

  List<String> openTitles(TasksBloc bloc) => [
    for (final task in bloc.state.openTasks) task.title,
  ];

  group('TasksBloc', () {
    blocTest<TasksBloc, TasksState>(
      'emits the open and completed tasks',
      build: buildSubscribed,
      verify: (bloc) => expect(
        bloc.state,
        TasksState(
          status: TasksStatus.success,
          openTasks: const [a, b, c],
          completedTasks: [done],
        ),
      ),
    );

    blocTest<TasksBloc, TasksState>(
      'adds a task with a trimmed title below the open tasks',
      build: buildSubscribed,
      act: (bloc) => bloc.add(const TaskAdded('  D  ')),
      verify: (bloc) => expect(openTitles(bloc), ['A', 'B', 'C', 'D']),
    );

    blocTest<TasksBloc, TasksState>(
      'does not add a task without a title',
      build: buildSubscribed,
      act: (bloc) => bloc.add(const TaskAdded('   ')),
      verify: (bloc) => expect(openTitles(bloc), ['A', 'B', 'C']),
    );

    blocTest<TasksBloc, TasksState>(
      'moves a task to the top',
      build: buildSubscribed,
      act: (bloc) async {
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TaskPrioritized(oldIndex: 2, newIndex: 0));
      },
      verify: (bloc) {
        expect(openTitles(bloc), ['C', 'A', 'B']);
        expect(repository.openTasks, const [c, a, b]);
      },
    );

    blocTest<TasksBloc, TasksState>(
      'moves a task to the bottom',
      build: buildSubscribed,
      act: (bloc) async {
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TaskPrioritized(oldIndex: 0, newIndex: 2));
      },
      verify: (bloc) => expect(openTitles(bloc), ['B', 'C', 'A']),
    );

    blocTest<TasksBloc, TasksState>(
      'completes an open task',
      build: buildSubscribed,
      act: (bloc) => bloc.add(const TaskCompletionToggled(b)),
      verify: (bloc) {
        expect(openTitles(bloc), ['A', 'C']);
        expect(bloc.state.completedTasks.first.title, 'B');
        expect(bloc.state.completedTasks.first.completedAt, isNotNull);
      },
    );

    blocTest<TasksBloc, TasksState>(
      'reopens a completed task below the open tasks',
      build: buildSubscribed,
      act: (bloc) => bloc.add(TaskCompletionToggled(done)),
      verify: (bloc) {
        expect(openTitles(bloc), ['A', 'B', 'C', 'Done']);
        expect(bloc.state.completedTasks, isEmpty);
      },
    );

    blocTest<TasksBloc, TasksState>(
      'deletes a task',
      build: buildSubscribed,
      act: (bloc) => bloc.add(const TaskDeleted(a)),
      verify: (bloc) => expect(openTitles(bloc), ['B', 'C']),
    );
  });
}
