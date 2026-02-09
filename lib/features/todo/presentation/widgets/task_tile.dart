import 'package:flutter/material.dart';

import '../../domain/entities/task.dart';
import '../../../../core/theme/app_theme.dart';

/// A single task row with checkbox, title, and optional edit/delete menu.
/// Tap checkbox: incomplete → onComplete, complete → onUncomplete (undo).
class TaskTile extends StatefulWidget {
  final Task task;
  final VoidCallback? onComplete;
  final VoidCallback? onUncomplete;
  final bool canComplete;
  final void Function(String taskId, String newTitle)? onEdit;
  final void Function(String taskId)? onDelete;

  const TaskTile({
    super.key,
    required this.task,
    this.onComplete,
    this.onUncomplete,
    this.canComplete = true,
    this.onEdit,
    this.onDelete,
  });

  @override
  State<TaskTile> createState() => _TaskTileState();
}

class _TaskTileState extends State<TaskTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTap() {
    if (!widget.canComplete) return;
    if (widget.task.isCompleted) {
      widget.onUncomplete?.call();
    } else {
      _controller.forward(from: 0);
      widget.onComplete?.call();
    }
  }

  Future<void> _showEditDialog() async {
    if (widget.onEdit == null) return;
    final controller = TextEditingController(text: widget.task.title);
    final newTitle = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit task'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Title',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (value) => Navigator.of(ctx).pop(value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (newTitle != null && newTitle.isNotEmpty) {
      widget.onEdit!(widget.task.id, newTitle);
    }
  }

  Future<void> _confirmDelete() async {
    if (widget.onDelete == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text(
          'Remove "${widget.task.title}"? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      widget.onDelete!(widget.task.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompleted = widget.task.isCompleted;
    final dimmedColor = AppTheme.completedTextColor(context);
    final successColor = AppTheme.successColor(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: widget.canComplete ? _onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _scaleAnimation,
                child: Icon(
                  isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                  size: 28,
                  color: isCompleted ? successColor : theme.colorScheme.outline,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: theme.textTheme.bodyLarge!.copyWith(
                    color: isCompleted ? dimmedColor : theme.colorScheme.onSurface,
                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                    decorationColor: dimmedColor,
                  ),
                  child: Text(widget.task.title),
                ),
              ),
              if (widget.onEdit != null || widget.onDelete != null)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) {
                    if (value == 'edit') _showEditDialog();
                    if (value == 'delete') _confirmDelete();
                  },
                  itemBuilder: (context) => [
                    if (widget.onEdit != null)
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 20),
                            SizedBox(width: 12),
                            Text('Edit'),
                          ],
                        ),
                      ),
                    if (widget.onDelete != null)
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, size: 20),
                            SizedBox(width: 12),
                            Text('Delete'),
                          ],
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
