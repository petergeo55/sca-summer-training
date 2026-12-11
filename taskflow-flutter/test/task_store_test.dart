import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow_flutter/data/task_store.dart';
import 'package:taskflow_flutter/models/task_item.dart';

void main() {
  group('TaskStore', () {
    test('adds a task and trims surrounding whitespace', () {
      final store = TaskStore(seedDemoTasks: false);
      store.addTask(title: '  Read about CNN  ', category: 'Study', priority: TaskPriority.high);
      expect(store.tasks, hasLength(1));
      expect(store.tasks.first.title, 'Read about CNN');
      expect(store.pendingCount, 1);
    });

    test('toggles completion and updates progress', () {
      final store = TaskStore(seedDemoTasks: false);
      store.addTask(title: 'Write report', category: 'Project', priority: TaskPriority.medium);
      final id = store.tasks.first.id;
      store.toggleTask(id);
      expect(store.completedCount, 1);
      expect(store.progress, 1.0);
    });

    test('filters active and completed tasks', () {
      final store = TaskStore();
      store.setFilter(TaskFilter.active);
      expect(store.visibleTasks.every((task) => !task.isCompleted), isTrue);
      store.setFilter(TaskFilter.completed);
      expect(store.visibleTasks.every((task) => task.isCompleted), isTrue);
    });

    test('deletes a task', () {
      final store = TaskStore(seedDemoTasks: false);
      store.addTask(title: 'Delete me', category: 'Personal', priority: TaskPriority.low);
      store.deleteTask(store.tasks.first.id);
      expect(store.tasks, isEmpty);
    });

    test('rejects a blank task title', () {
      final store = TaskStore(seedDemoTasks: false);
      expect(() => store.addTask(title: ' ', category: 'Study', priority: TaskPriority.low), throwsArgumentError);
    });
  });
}
