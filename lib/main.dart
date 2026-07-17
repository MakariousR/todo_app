import 'package:flutter/material.dart';
import 'models/task_models.dart';
import 'pages/home_page.dart';
import 'services/export_import_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';
import 'widgets/dialogs.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TodoApp());
}

class TodoApp extends StatefulWidget {
  const TodoApp({super.key});

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  final StorageService _storage = StorageService();
  final ExportImportService _exportImport = ExportImportService();

  final GlobalKey<ScaffoldMessengerState> _messengerKey =
  GlobalKey<ScaffoldMessengerState>();

  AppData _appData = AppData();
  ThemeMode _themeMode = ThemeMode.system;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final data = await _storage.loadData();
    final mode = await _storage.loadThemeMode();
    setState(() {
      _appData = data;
      _themeMode = mode;
      _loading = false;
    });
  }

  Future<void> _persist() => _storage.saveData(_appData);

  void _refresh() => setState(() {});

  void _showSnack(String message) {
    _messengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // ---------------------------------------------------------------------
  // Theme
  // ---------------------------------------------------------------------

  void _onThemeModeChanged(ThemeMode mode) {
    setState(() => _themeMode = mode);
    _storage.saveThemeMode(mode);
  }

  // ---------------------------------------------------------------------
  // Groups
  // ---------------------------------------------------------------------

  TaskGroup _findOrCreateGroup(String? groupId, String? newGroupName) {
    if (newGroupName != null) {
      final group = TaskGroup(id: generateId(), name: newGroupName);
      _appData.groups.add(group);
      return group;
    }
    return _appData.groups.firstWhere((g) => g.id == groupId);
  }

  void _renameGroup(String groupId, String newName) {
    final group = _appData.groups.firstWhere((g) => g.id == groupId);
    setState(() => group.name = newName);
    _persist();
  }

  void _deleteGroup(String groupId) {
    setState(() => _appData.groups.removeWhere((g) => g.id == groupId));
    _persist();
  }

  // ---------------------------------------------------------------------
  // Tasks
  // ---------------------------------------------------------------------

  void _createTask(TaskFormResult result) {
    setState(() {
      final group = _findOrCreateGroup(result.groupId, result.newGroupName);
      group.tasks.add(TaskItem(
        id: generateId(),
        title: result.title,
        status: result.status,
      ));
    });
    _persist();
  }

  void _editTask(String groupId, String taskId, TaskFormResult result) {
    final group = _appData.groups.firstWhere((g) => g.id == groupId);
    final task = group.tasks.firstWhere((t) => t.id == taskId);
    task.title = result.title;
    task.status = result.status;
    _persist();
  }

  void _deleteTask(String groupId, String taskId) {
    final group = _appData.groups.firstWhere((g) => g.id == groupId);
    group.tasks.removeWhere((t) => t.id == taskId);
    _persist();
  }

  void _cycleStatus(String groupId, String taskId) {
    final group = _appData.groups.firstWhere((g) => g.id == groupId);
    final task = group.tasks.firstWhere((t) => t.id == taskId);
    task.status = task.status.next;
    _persist();
  }

  // ---------------------------------------------------------------------
  // Export / Import
  // ---------------------------------------------------------------------

  Future<void> _handleExport() async {
    final ok = await _exportImport.exportData(_appData);
    _showSnack(ok ? 'Data exported successfully' : 'Export cancelled');
  }

  Future<void> _handleImport() async {
    final imported = await _exportImport.importData();
    if (imported == null) {
      _showSnack('Import cancelled or file could not be read');
      return;
    }
    setState(() => _appData = imported);
    await _persist();
    _showSnack('Data imported successfully');
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp(
      title: 'To Do',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      home: HomePage(
        appData: _appData,
        themeMode: _themeMode,
        onThemeModeChanged: _onThemeModeChanged,
        onCreateTask: _createTask,
        onRenameGroup: _renameGroup,
        onDeleteGroup: _deleteGroup,
        onCycleStatus: _cycleStatus,
        onEditTask: _editTask,
        onDeleteTask: _deleteTask,
        onExport: _handleExport,
        onImport: _handleImport,
        onRefresh: _refresh,
      ),
    );
  }
}