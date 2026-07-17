import 'dart:math';

/// Status of a single task, mapped to a color in the UI.
enum TaskStatus { notStarted, inProgress, completed }

extension TaskStatusX on TaskStatus {
  String get label {
    switch (this) {
      case TaskStatus.notStarted:
        return 'Not started';
      case TaskStatus.inProgress:
        return 'In progress';
      case TaskStatus.completed:
        return 'Completed';
    }
  }

  /// Cycles not started -> in progress -> completed -> not started.
  TaskStatus get next {
    switch (this) {
      case TaskStatus.notStarted:
        return TaskStatus.inProgress;
      case TaskStatus.inProgress:
        return TaskStatus.completed;
      case TaskStatus.completed:
        return TaskStatus.notStarted;
    }
  }

  static TaskStatus fromName(String? name) {
    return TaskStatus.values.firstWhere(
      (e) => e.name == name,
      orElse: () => TaskStatus.notStarted,
    );
  }
}

String generateId() {
  final rand = Random();
  final timestamp = DateTime.now().microsecondsSinceEpoch;
  final suffix = rand.nextInt(999999);
  return '$timestamp-$suffix';
}

class TaskItem {
  String id;
  String title;
  TaskStatus status;
  DateTime createdAt;

  TaskItem({
    required this.id,
    required this.title,
    this.status = TaskStatus.notStarted,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    return TaskItem(
      id: json['id'] as String? ?? generateId(),
      title: json['title'] as String? ?? '',
      status: TaskStatusX.fromName(json['status'] as String?),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
      };
}

class TaskGroup {
  String id;
  String name;
  List<TaskItem> tasks;

  TaskGroup({
    required this.id,
    required this.name,
    List<TaskItem>? tasks,
  }) : tasks = tasks ?? [];

  int get completedCount =>
      tasks.where((t) => t.status == TaskStatus.completed).length;

  double get progress => tasks.isEmpty ? 0 : completedCount / tasks.length;

  factory TaskGroup.fromJson(Map<String, dynamic> json) {
    return TaskGroup(
      id: json['id'] as String? ?? generateId(),
      name: json['name'] as String? ?? '',
      tasks: (json['tasks'] as List<dynamic>? ?? [])
          .map((t) => TaskItem.fromJson(t as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'tasks': tasks.map((t) => t.toJson()).toList(),
      };
}

/// The full app state that gets persisted and exported/imported.
class AppData {
  List<TaskGroup> groups;

  AppData({List<TaskGroup>? groups}) : groups = groups ?? [];

  factory AppData.fromJson(Map<String, dynamic> json) {
    return AppData(
      groups: (json['groups'] as List<dynamic>? ?? [])
          .map((g) => TaskGroup.fromJson(g as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'version': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'groups': groups.map((g) => g.toJson()).toList(),
      };

  AppData copy() => AppData.fromJson(toJson());
}
