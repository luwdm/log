import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:work_log/domain/models/task.dart';
import 'package:work_log/domain/task_repository.dart';
import 'package:work_log/l10n/arb/app_localizations.dart';
import 'package:work_log/tasks/tasks.dart';

import '../helpers/fake_task_repository.dart';

void main() {
  late FakeTaskRepository repository;

  setUp(() {
    repository = FakeTaskRepository([
      const Task(id: 1, title: 'A'),
      const Task(id: 2, title: 'B'),
      const Task(id: 3, title: 'C'),
      Task(id: 4, title: 'Done', completedAt: DateTime(2026, 11, 30)),
    ]);
  });

  Future<void> pumpTasksPage(WidgetTester tester) async {
    await tester.pumpWidget(
      RepositoryProvider<TaskRepository>.value(
        value: repository,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TasksPage(),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('shows open tasks by priority and completed tasks', (
    tester,
  ) async {
    await pumpTasksPage(tester);

    expect(find.text('Open (3)'), findsOneWidget);
    expect(find.text('Done (1)'), findsOneWidget);
    expect(find.text('Done on Nov 30, 2026'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('A')).dy,
      lessThan(tester.getTopLeft(find.text('B')).dy),
    );
  });

  testWidgets('adds a task', (tester) async {
    await pumpTasksPage(tester);

    await tester.enterText(find.byType(TextField), 'D');
    await tester.tap(find.text('Add'));
    await tester.pump();

    expect(find.text('D'), findsOneWidget);
    expect(find.text('Open (4)'), findsOneWidget);
  });

  testWidgets('completes a task with its checkbox', (tester) async {
    await pumpTasksPage(tester);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();

    expect(find.text('Open (2)'), findsOneWidget);
    expect(find.text('Done (2)'), findsOneWidget);
  });

  testWidgets('prioritizes a task by dragging it to the top', (tester) async {
    await pumpTasksPage(tester);

    final handleOfC = find.byIcon(Icons.drag_handle).at(2);
    final gesture = await tester.startGesture(tester.getCenter(handleOfC));
    await tester.pump();
    await gesture.moveBy(const Offset(0, -200));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(repository.openTasks.map((task) => task.title), ['C', 'A', 'B']);
    expect(find.text('1.'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('C')).dy,
      lessThan(tester.getTopLeft(find.text('A')).dy),
    );
  });
}
