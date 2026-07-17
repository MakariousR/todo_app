import 'package:flutter/material.dart';
import '../models/task_models.dart';

/// Confirms a destructive action (deleting a task or a group).
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Prompts for a single line of text (used for renaming and creating groups).
Future<String?> promptForText(
  BuildContext context, {
  required String title,
  String? initialValue,
  String confirmLabel = 'Save',
  String hintText = '',
}) async {
  final controller = TextEditingController(text: initialValue);
  final result = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: InputDecoration(hintText: hintText),
        onSubmitted: (value) {
          if (value.trim().isNotEmpty) {
            Navigator.of(context).pop(value.trim());
          }
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final value = controller.text.trim();
            if (value.isNotEmpty) {
              Navigator.of(context).pop(value);
            }
          },
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  controller.dispose();
  return result;
}

/// Dialog used to create a new task, either inside an existing group or a
/// brand-new one, and also used to edit an existing task's title/status.
class TaskFormDialog extends StatefulWidget {
  final List<TaskGroup> groups;
  final String? initialGroupId;
  final TaskItem? existingTask;
  final bool lockGroup;

  const TaskFormDialog({
    super.key,
    required this.groups,
    this.initialGroupId,
    this.existingTask,
    this.lockGroup = false,
  });

  @override
  State<TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends State<TaskFormDialog>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _titleController;
  late final TextEditingController _newGroupController;
  late TaskStatus _status;
  bool _useNewGroup = false;
  String? _selectedGroupId;
  late TabController _tabController;

  bool get isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.existingTask?.title ?? '');
    _newGroupController = TextEditingController();
    _status = widget.existingTask?.status ?? TaskStatus.notStarted;
    _selectedGroupId = widget.initialGroupId ??
        (widget.groups.isNotEmpty ? widget.groups.first.id : null);
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() => _useNewGroup = _tabController.index == 1);
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _newGroupController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    String? groupId = _selectedGroupId;
    String? newGroupName;
    final creatingNewGroup =
        !widget.lockGroup && (_useNewGroup || widget.groups.isEmpty);
    if (creatingNewGroup) {
      newGroupName = _newGroupController.text.trim();
      if (newGroupName.isEmpty) return;
      groupId = null;
    } else if (groupId == null) {
      return;
    }

    Navigator.of(context).pop(
      TaskFormResult(
        title: title,
        status: _status,
        groupId: groupId,
        newGroupName: newGroupName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showGroupPicker = !widget.lockGroup;
    return AlertDialog(
      title: Text(isEditing ? 'Edit task' : 'New task'),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Task name'),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 20),
            if (showGroupPicker) ...[
              if (widget.groups.isNotEmpty)
                TabBar(
                  controller: _tabController,
                  tabs: const [
                    Tab(text: 'Existing group'),
                    Tab(text: 'New group'),
                  ],
                ),
              const SizedBox(height: 12),
              if (widget.groups.isEmpty || _useNewGroup)
                TextField(
                  controller: _newGroupController,
                  decoration:
                      const InputDecoration(hintText: 'New group name'),
                )
              else
                DropdownButtonFormField<String>(
                  value: _selectedGroupId,
                  isExpanded: true,
                  items: widget.groups
                      .map((g) => DropdownMenuItem(
                            value: g.id,
                            child: Text(g.name, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (value) => setState(() => _selectedGroupId = value),
                ),
              const SizedBox(height: 20),
            ],
            Text('Status', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: TaskStatus.values.map((s) {
                final selected = _status == s;
                return ChoiceChip(
                  label: Text(s.label),
                  selected: selected,
                  onSelected: (_) => setState(() => _status = s),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isEditing ? 'Save' : 'Create'),
        ),
      ],
    );
  }
}

class TaskFormResult {
  final String title;
  final TaskStatus status;
  final String? groupId;
  final String? newGroupName;

  TaskFormResult({
    required this.title,
    required this.status,
    this.groupId,
    this.newGroupName,
  });
}
