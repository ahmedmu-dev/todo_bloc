import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/today_tasks/today_tasks_bloc.dart';
import '../widgets/add_task_field.dart';
import '../widgets/task_tile.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: AddTaskField(
              hint: 'Add a task for today',
              onSubmitted: (title) =>
                  context.read<TodayTasksBloc>().add(TodayTaskAdded(title)),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: BlocConsumer<TodayTasksBloc, TodayTasksState>(
              listener: (context, state) {
                if (state.errorMessage != null) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
                }
              },
              builder: (context, state) {
                final tasks = state.tasks;
                final showLoading =
                    state.status == TodayTasksStatus.initial ||
                    (state.status == TodayTasksStatus.loading && tasks.isEmpty);
                if (showLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (tasks.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.today_outlined,
                            size: 64,
                            color: Theme.of(context).colorScheme.outline,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No tasks for today',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Add a task above or plan for tomorrow—they\'ll appear here at midnight.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<TodayTasksBloc>().add(
                      const TodayTasksRefreshed(),
                    );
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: tasks.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return TaskTile(
                        key: ValueKey(task.id),
                        task: task,
                        canComplete: true,
                        onComplete: () => context.read<TodayTasksBloc>().add(
                          TodayTaskCompleted(task.id),
                        ),
                        onUncomplete: () => context.read<TodayTasksBloc>().add(
                          TodayTaskUncompleted(task.id),
                        ),
                        onEdit: (taskId, newTitle) => context
                            .read<TodayTasksBloc>()
                            .add(TodayTaskTitleUpdated(taskId, newTitle)),
                        onDelete: (taskId) => context
                            .read<TodayTasksBloc>()
                            .add(TodayTaskDeleted(taskId)),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
