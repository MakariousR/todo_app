import 'package:flutter/material.dart';
import '../models/task_models.dart';
import '../widgets/dialogs.dart';
import '../widgets/group_card.dart';
import 'group_detail_page.dart';

class HomePage extends StatelessWidget {
  final AppData appData;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final void Function(TaskFormResult result) onCreateTask;
  final void Function(String groupId, String newName) onRenameGroup;
  final void Function(String groupId) onDeleteGroup;
  final void Function(String groupId, String taskId) onCycleStatus;
  final void Function(String groupId, String taskId, TaskFormResult result)
  onEditTask;
  final void Function(String groupId, String taskId) onDeleteTask;
  final VoidCallback onExport;
  final VoidCallback onImport;
  final VoidCallback onRefresh;

  const HomePage({
    super.key,
    required this.appData,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.onCreateTask,
    required this.onRenameGroup,
    required this.onDeleteGroup,
    required this.onCycleStatus,
    required this.onEditTask,
    required this.onDeleteTask,
    required this.onExport,
    required this.onImport,
    required this.onRefresh,
  });

  Future<void> _openCreateTaskDialog(BuildContext context,
      {String? initialGroupId}) async {
    final result = await showDialog<TaskFormResult>(
      context: context,
      builder: (context) => TaskFormDialog(
        groups: appData.groups,
        initialGroupId: initialGroupId,
      ),
    );
    if (result != null) onCreateTask(result);
  }

  Future<void> _openRenameGroupDialog(
      BuildContext context, TaskGroup group) async {
    final newName = await promptForText(
      context,
      title: 'Rename group',
      initialValue: group.name,
      confirmLabel: 'Rename',
    );
    if (newName != null && newName != group.name) {
      onRenameGroup(group.id, newName);
    }
  }

  Future<void> _confirmDeleteGroup(
      BuildContext context, TaskGroup group) async {
    final ok = await confirmDelete(
      context,
      title: 'Delete "${group.name}"?',
      message:
      'This removes the group and all ${group.tasks.length} task(s) inside it.',
    );
    if (ok) onDeleteGroup(group.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('To Do'),
        actions: [
          PopupMenuButton<ThemeMode>(
            tooltip: 'Theme',
            icon: Icon(themeMode == ThemeMode.dark
                ? Icons.dark_mode_outlined
                : themeMode == ThemeMode.light
                ? Icons.light_mode_outlined
                : Icons.brightness_auto_outlined),
            onSelected: onThemeModeChanged,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: ThemeMode.light,
                child: ListTile(
                  leading: Icon(Icons.light_mode_outlined),
                  title: Text('Light'),
                ),
              ),
              PopupMenuItem(
                value: ThemeMode.dark,
                child: ListTile(
                  leading: Icon(Icons.dark_mode_outlined),
                  title: Text('Dark'),
                ),
              ),
              PopupMenuItem(
                value: ThemeMode.system,
                child: ListTile(
                  leading: Icon(Icons.brightness_auto_outlined),
                  title: Text('System'),
                ),
              ),
            ],
          ),
          PopupMenuButton<String>(
            tooltip: 'Backup',
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'export') onExport();
              if (value == 'import') onImport();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'export',
                child: ListTile(
                  leading: Icon(Icons.upload_outlined),
                  title: Text('Export data'),
                ),
              ),
              PopupMenuItem(
                value: 'import',
                child: ListTile(
                  leading: Icon(Icons.download_outlined),
                  title: Text('Import data'),
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: appData.groups.isEmpty
          ? _EmptyState(onCreate: () => _openCreateTaskDialog(context))
          : ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        itemCount: appData.groups.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final group = appData.groups[index];
          return GroupCard(
            group: group,
            onTap: () async {
              await Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => GroupDetailPage(
                  group: group,
                  onCycleStatus: (taskId) =>
                      onCycleStatus(group.id, taskId),
                  onEditTask: (taskId, result) =>
                      onEditTask(group.id, taskId, result),
                  onDeleteTask: (taskId) =>
                      onDeleteTask(group.id, taskId),
                  onAddTask: () => _openCreateTaskDialog(context,
                      initialGroupId: group.id),
                ),
              ));
              onRefresh();
            },
            onRename: () => _openRenameGroupDialog(context, group),
            onDelete: () => _confirmDeleteGroup(context, group),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateTaskDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('New task'),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onCreate;
  const _EmptyState({required this.onCreate});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.checklist_rtl, size: 64, color: scheme.outline),
            const SizedBox(height: 16),
            Text(
              'No tasks yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Create your first group and task to get started.',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: const Text('New task'),
            ),
          ],
        ),
      ),
    );
  }
}