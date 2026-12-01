import 'package:material_ui/material_ui.dart';
import 'package:work_log/domain/models/task.dart';
import 'package:work_log/l10n/arb/app_localizations.dart';

/// A task with a checkbox to complete it.
///
/// An open task shows its [priority] and, if [index] is given, a handle to
/// drag it to another position in the surrounding reorderable list.
class const TaskItem({
  required final Task task,
  required final ValueChanged<Task> onToggled,
  required final ValueChanged<Task> onDeleted,
  final int? priority,
  final int? index,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final completedAt = task.completedAt;
    final index = this.index;

    return Padding(
      padding: const .symmetric(vertical: 4),
      child: Material(
        color: completedAt == null
            ? colorScheme.surfaceContainer
            : colorScheme.surfaceContainerLow,
        borderRadius: .circular(16),
        child: Padding(
          padding: const .symmetric(horizontal: 8, vertical: 4),
          child: Row(
            spacing: 4,
            children: [
              Checkbox(
                value: task.isCompleted,
                onChanged: (_) => onToggled(task),
              ),
              if (priority != null)
                Text(
                  '$priority.',
                  style: textTheme.titleSmall?.copyWith(
                    color: colorScheme.primary,
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: const .symmetric(horizontal: 4, vertical: 8),
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        task.title,
                        style: textTheme.bodyLarge?.copyWith(
                          color: completedAt == null
                              ? colorScheme.onSurface
                              : colorScheme.onSurfaceVariant,
                          decoration: completedAt == null
                              ? null
                              : TextDecoration.lineThrough,
                        ),
                      ),
                      if (completedAt != null)
                        Text(
                          l10n.taskCompletedOnDateFormat(completedAt),
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.deleteTask,
                onPressed: () => onDeleted(task),
                icon: const Icon(Icons.delete_outline),
              ),
              if (index != null)
                ReorderableDragStartListener(
                  index: index,
                  child: Tooltip(
                    message: l10n.dragToPrioritize,
                    child: const Padding(
                      padding: .all(8),
                      child: Icon(Icons.drag_handle),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
