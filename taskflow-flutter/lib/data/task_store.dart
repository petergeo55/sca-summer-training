import 'package:flutter/foundation.dart';

import '../models/task_item.dart';

/// In-memory state holder for the TaskFlow demo application.
/// Tasks reset when the app process is restarted; local persistence is not included.
class TaskStore extends ChangeNotifier {
  TaskStore({bool seedDemoTasks = true}) {
    if (seedDemoTasks) {
      _tasks.addAll(const [
        TaskItem(
          id: 1,
          title: 'Review Flutter widgets',
          note: 'Revise layout and navigation',
          category: 'Study',
          priority: TaskPriority.high,
          isCompleted: true,
        ),
        TaskItem(
          id: 2,
          title: 'Finish AI project notes',
          note: 'Summarize model evaluation',
          category: 'Project',
          priority: TaskPriority.medium,
        ),
        TaskItem(
          id: 3,
          title: 'Organize weekly plan',
          category: 'Personal',
          priority: TaskPriority.low,
        ),
      ]);
      _nextId = 4;
    }
  }

  final List<TaskItem> _tasks = [];
  int _nextId = 1;
  TaskFilter _filter = TaskFilter.all;

  List<TaskItem> get tasks => List.unmodifiable(_tasks);
  TaskFilter get filter => _filter;
  int get completedCount => _tasks.where((task) => task.isCompleted).length;
  int get pendingCount => _tasks.length - completedCount;
  double get progress => _tasks.isEmpty ? 0 : completedCount / _tasks.length;

  List<TaskItem> get visibleTasks {
    final matching = switch (_filter) {
      TaskFilter.all => _tasks,
      TaskFilter.active => _tasks.where((task) => !task.isCompleted).toList(),
      TaskFilter.completed => _tasks.where((task) => task.isCompleted).toList(),
    };
    return List.unmodifiable(matching);
  }

  void setFilter(TaskFilter filter) {
    if (_filter == filter) return;
    _filter = filter;
    notifyListeners();
  }

  void addTask({
    required String title,
    required String category,
    required TaskPriority priority,
    String note = '',
  }) {
    final cleanedTitle = title.trim();
    if (cleanedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Task title must not be empty.');
    }
    _tasks.insert(
      0,
      TaskItem(
        id: _nextId++,
        title: cleanedTitle,
        note: note.trim(),
        category: category,
        priority: priority,
      ),
    );
    notifyListeners();
  }

  void toggleTask(int id) {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) return;
    _tasks[index] = _tasks[index].copyWith(isCompleted: !_tasks[index].isCompleted);
    notifyListeners();
  }

  void deleteTask(int id) {
    final oldLength = _tasks.length;
    _tasks.removeWhere((task) => task.id == id);
    if (_tasks.length != oldLength) notifyListeners();
  }
}
