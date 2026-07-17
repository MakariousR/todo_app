import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_models.dart';

class StorageService {
  static const String _dataKey = 'todo_app_data_v1';
  static const String _themeKey = 'todo_app_theme_mode';

  /// Legacy keys used by the previous version of the app, kept only so we
  /// can migrate a user's existing data instead of losing it.
  static const List<String> _legacyReservedKeys = [_dataKey, _themeKey];

  Future<AppData> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_dataKey);
    if (raw != null) {
      try {
        return AppData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        // Fall through to migration / empty state if parsing fails.
      }
    }
    // Attempt to migrate data from the old flat "group -> List<String>" format.
    final migrated = _migrateLegacyData(prefs);
    if (migrated != null) {
      await saveData(migrated);
      return migrated;
    }
    return AppData();
  }

  AppData? _migrateLegacyData(SharedPreferences prefs) {
    final keys = prefs.getKeys().where((k) => !_legacyReservedKeys.contains(k));
    if (keys.isEmpty) return null;
    final groups = <TaskGroup>[];
    for (final key in keys) {
      final list = prefs.getStringList(key);
      if (list == null) continue;
      final tasks = list.map((entry) {
        final parts = entry.split('|||');
        final title = parts.isNotEmpty ? parts[0] : entry;
        final colorName = parts.length > 1 ? parts[1] : 'red';
        TaskStatus status;
        switch (colorName) {
          case 'green':
            status = TaskStatus.completed;
            break;
          case 'yellow':
            status = TaskStatus.inProgress;
            break;
          default:
            status = TaskStatus.notStarted;
        }
        return TaskItem(id: generateId(), title: title, status: status);
      }).toList();
      groups.add(TaskGroup(id: generateId(), name: key, tasks: tasks));
    }
    return groups.isEmpty ? null : AppData(groups: groups);
  }

  Future<void> saveData(AppData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dataKey, jsonEncode(data.toJson()));
  }

  Future<ThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_themeKey);
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
  }
}
