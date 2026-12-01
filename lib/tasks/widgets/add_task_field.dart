import 'package:material_ui/material_ui.dart';
import 'package:work_log/l10n/arb/app_localizations.dart';

/// An input to add a task, which is cleared after a task was added.
class const AddTaskField({required final ValueChanged<String> onAdd, super.key})
    extends StatefulWidget {
  @override
  State<AddTaskField> createState() => _AddTaskFieldState();
}

class _AddTaskFieldState extends State<AddTaskField> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _add() {
    if (_controller.text.trim().isEmpty) return;
    widget.onAdd(_controller.text);
    _controller.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            textInputAction: .done,
            onSubmitted: (_) => _add(),
            decoration: InputDecoration(hintText: l10n.whatNeedsToBeDone),
          ),
        ),
        FilledButton(onPressed: _add, child: Text(l10n.add)),
      ],
    );
  }
}
