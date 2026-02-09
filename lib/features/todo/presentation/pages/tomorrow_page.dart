import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/tomorrow_tasks/tomorrow_tasks_bloc.dart';
import '../widgets/add_task_field.dart';
import '../widgets/task_tile.dart';

class TomorrowPage extends StatelessWidget {
  const TomorrowPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tomorrow')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: AddTaskField(
              hint: 'Add a task for tomorrow',
              onSubmitted: (title) => context.read<TomorrowTasksBloc>().add(
                TomorrowTaskAdded(title),
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: BlocConsumer<TomorrowTasksBloc, TomorrowTasksState>(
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
                    state.status == TomorrowTasksStatus.initial ||
                    (state.status == TomorrowTasksStatus.loading &&
                        tasks.isEmpty);
                if (showLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (tasks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.wb_sunny_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No tasks for tomorrow yet',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add tasks above to plan your day.',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<TomorrowTasksBloc>().add(
                      const TomorrowTasksRefreshed(),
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
                        canComplete: false,
                        onEdit: (taskId, newTitle) => context
                            .read<TomorrowTasksBloc>()
                            .add(TomorrowTaskTitleUpdated(taskId, newTitle)),
                        onDelete: (taskId) => context
                            .read<TomorrowTasksBloc>()
                            .add(TomorrowTaskDeleted(taskId)),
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
