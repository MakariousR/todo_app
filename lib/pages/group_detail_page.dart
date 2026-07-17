import 'package:flutter/material.dart';
import '../models/task_models.dart';
import '../widgets/dialogs.dart';
import '../widgets/task_tile.dart';

class GroupDetailPage extends StatefulWidget {
  final TaskGroup group;
  final void Function(String taskId) onCycleStatus;
  final void Function(String taskId, TaskFormResult result) onEditTask;
  final void Function(String taskId) onDeleteTask;
  final Future<void> Function() onAddTask;

  const GroupDetailPage({
    super.key,
    required this.group,
    required this.onCycleStatus,
    required this.onEditTask,
    required this.onDeleteTask,
    required this.onAddTask,
  });

  @override
  State<GroupDetailPage> createState() => _GroupDetailPageState();
}

class _GroupDetailPageState extends State<GroupDetailPage> {
  Future<void> _openEditTaskDialog(TaskItem task) async {
    final result = await showDialog<TaskFormResult>(
      context: context,
      builder: (context) => TaskFormDialog(
        groups: [widget.group],
        initialGroupId: widget.group.id,
        existingTask: task,
        lockGroup: true,
      ),
    );
    if (result != null) {
      setState(() => widget.onEditTask(task.id, result));
    }
  }

  Future<void> _confirmDeleteTask(TaskItem task) async {
    final ok = await confirmDelete(
      context,
      title: 'Delete "${task.title}"?',
      message: 'This task will be permanently removed.',
    );
    if (ok) {
      setState(() => widget.onDeleteTask(task.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = widget.group.tasks;
    return Scaffold(
      appBar: AppBar(title: Text(widget.group.name)),
      body: tasks.isEmpty
          ? Center(
              child: Text(
                'No tasks in this group yet',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Theme.of(context).colorScheme.outline),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: tasks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final task = tasks[index];
                return TaskTile(
                  task: task,
                  onStatusTap: () =>
                      setState(() => widget.onCycleStatus(task.id)),
                  onEdit: () => _openEditTaskDialog(task),
                  onDelete: () => _confirmDeleteTask(task),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await widget.onAddTask();
          if (mounted) setState(() {});
        },
        icon: const Icon(Icons.add),
        label: const Text('New task'),
      ),
    );
  }
}
