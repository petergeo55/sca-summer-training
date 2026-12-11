import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/task_store.dart';

void main() {
  test('add, toggle and remove a task', () {
    final store = TaskStore();
    store.add('Test task');
    expect(store.tasks.length, 1);
    expect(store.doneCount, 0);

    final id = store.tasks.first.id;
    store.toggle(id);
    expect(store.doneCount, 1);

    store.remove(id);
    expect(store.tasks, isEmpty);
  });
}
