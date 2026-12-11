import 'package:flutter/foundation.dart';
import 'task.dart';

// إدارة الحالة (State Management) باستخدام ChangeNotifier.
// أي شاشة بتسمع للـ store بتتحدث تلقائيًا لما نستدعي notifyListeners().
class TaskStore extends ChangeNotifier {
  final List<Task> _tasks = [];
  bool _loading = false;
  int _nextId = 1;

  List<Task> get tasks => List.unmodifiable(_tasks);
  bool get loading => _loading;
  int get doneCount => _tasks.where((t) => t.done).length;

  // دالة async: بتحاكي تحميل البيانات من مصدر خارجي (API / قاعدة بيانات)
  // باستخدام Future و async/await.
  Future<void> load() async {
    _loading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    _tasks
      ..clear()
      ..addAll([
        Task(id: _nextId++, title: 'Learn Dart basics', note: 'Variables, OOP, async'),
        Task(id: _nextId++, title: 'Build first Flutter screen'),
        Task(id: _nextId++, title: 'Write the training report', note: 'Add screenshots'),
      ]);

    _loading = false;
    notifyListeners();
  }

  void add(String title, {String? note}) {
    _tasks.add(Task(id: _nextId++, title: title, note: note));
    notifyListeners();
  }

  void toggle(int id) {
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i == -1) return;
    _tasks[i] = _tasks[i].copyWith(done: !_tasks[i].done);
    notifyListeners();
  }

  void remove(int id) {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}
