import 'package:flutter/material.dart';

/// Text field + submit for adding a new task.
/// Caller provides onSubmitted(title); empty submit is no-op.
class AddTaskField extends StatefulWidget {
  final ValueChanged<String> onSubmitted;
  final String hint;
  final bool enabled;

  const AddTaskField({
    super.key,
    required this.onSubmitted,
    this.hint = 'Add a task',
    this.enabled = true,
  });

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

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSubmitted(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      enabled: widget.enabled,
      decoration: InputDecoration(
        hintText: widget.hint,
        suffixIcon: IconButton(
          icon: const Icon(Icons.add_circle_outline),
          onPressed: _submit,
        ),
      ),
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _submit(),
    );
  }
}
