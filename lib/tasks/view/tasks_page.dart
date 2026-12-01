import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:work_log/domain/models/task.dart';
import 'package:work_log/domain/task_repository.dart';
import 'package:work_log/l10n/arb/app_localizations.dart';
import 'package:work_log/router/router.dart';
import 'package:work_log/tasks/bloc/tasks_bloc.dart';
import 'package:work_log/tasks/widgets/widgets.dart';
import 'package:work_log/theme/app_sizes.dart';

class const TasksPage({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          TasksBloc(context.read<TaskRepository>())
            ..add(const TasksSubscriptionRequested()),
      child: const TasksPageView(),
    );
  }
}

class const TasksPageView({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tasks),
        centerTitle: true,
        leading: IconButton(
          tooltip: l10n.logs,
          onPressed: () => const LogsRoute().go(context),
          icon: const Icon(Icons.book_outlined),
        ),
      ),
      body: const _TasksBody(),
    );
  }
}

class const _TasksBody() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = context.select((TasksBloc bloc) => bloc.state.status);

    return switch (status) {
      .loading => const Center(child: CircularProgressIndicator()),
      .failure => Center(child: Text(l10n.somethingWentWrong)),
      .success => const _TaskLists(),
    };
  }
}

class const _TaskLists() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<TasksBloc>();
    final openTasks = context.select((TasksBloc bloc) => bloc.state.openTasks);
    final completedTasks = context.select(
      (TasksBloc bloc) => bloc.state.completedTasks,
    );

    void toggle(Task task) => bloc.add(TaskCompletionToggled(task));
    void delete(Task task) => bloc.add(TaskDeleted(task));

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxWidth),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const .fromLTRB(16, 12, 16, 0),
              sliver: SliverToBoxAdapter(
                child: AddTaskField(
                  onAdd: (title) => bloc.add(TaskAdded(title)),
                ),
              ),
            ),
            _SectionHeader(title: l10n.openTasks, count: openTasks.length),
            if (openTasks.isEmpty)
              SliverPadding(
                padding: const .symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(child: Text(l10n.noOpenTasks)),
              )
            else
              SliverPadding(
                padding: const .symmetric(horizontal: 16),
                sliver: SliverReorderableList(
                  itemCount: openTasks.length,
                  onReorderItem: (oldIndex, newIndex) => bloc.add(
                    TaskPrioritized(oldIndex: oldIndex, newIndex: newIndex),
                  ),
                  itemBuilder: (context, index) {
                    final task = openTasks[index];
                    return TaskItem(
                      key: ValueKey(task.id),
                      task: task,
                      priority: index + 1,
                      index: index,
                      onToggled: toggle,
                      onDeleted: delete,
                    );
                  },
                ),
              ),
            if (completedTasks.isNotEmpty) ...[
              _SectionHeader(
                title: l10n.completedTasks,
                count: completedTasks.length,
              ),
              SliverPadding(
                padding: const .fromLTRB(16, 0, 16, 16),
                sliver: SliverList.builder(
                  itemCount: completedTasks.length,
                  itemBuilder: (context, index) {
                    final task = completedTasks[index];
                    return TaskItem(
                      key: ValueKey(task.id),
                      task: task,
                      onToggled: toggle,
                      onDeleted: delete,
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class const _SectionHeader({
  required final String title,
  required final int count,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);

    return SliverPadding(
      padding: const .fromLTRB(20, 24, 20, 8),
      sliver: SliverToBoxAdapter(
        child: Text(
          '$title ($count)',
          style: textTheme.titleMedium?.copyWith(color: colorScheme.onSurface),
        ),
      ),
    );
  }
}
