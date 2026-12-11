import 'package:flutter/material.dart';
import 'task_store.dart';

void main() => runApp(const TodoApp());

// StatelessWidget: مفيش state داخلي، بيبني الـ MaterialApp بس.
class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const TaskListScreen(),
    );
  }
}

// StatefulWidget: بيملك الـ store ويحمّل البيانات مرة واحدة في initState.
class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TaskStore store = TaskStore();

  @override
  void initState() {
    super.initState();
    store.load();
  }

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  // Navigation: فتح شاشة جديدة وانتظار النتيجة (Future).
  Future<void> _openAddScreen() async {
    final result = await Navigator.push<({String title, String? note})>(
      context,
      MaterialPageRoute(builder: (_) => const AddTaskScreen()),
    );
    if (result != null) {
      store.add(result.title, note: result.note);
    }
  }

  @override
  Widget build(BuildContext context) {
    // ListenableBuilder بيعيد بناء الواجهة كل ما الـ store يتغير.
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('My Tasks'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text('${store.doneCount}/${store.tasks.length} done'),
                ),
              ),
            ],
          ),
          body: store.loading
              ? const Center(child: CircularProgressIndicator())
              : store.tasks.isEmpty
                  ? const Center(child: Text('No tasks yet. Tap + to add one.'))
                  : ListView.builder(
                      itemCount: store.tasks.length,
                      itemBuilder: (context, index) {
                        final task = store.tasks[index];
                        return Dismissible(
                          key: ValueKey(task.id),
                          background: Container(
                            color: Colors.red.shade300,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          direction: DismissDirection.endToStart,
                          onDismissed: (_) => store.remove(task.id),
                          child: CheckboxListTile(
                            value: task.done,
                            onChanged: (_) => store.toggle(task.id),
                            title: Text(
                              task.title,
                              style: TextStyle(
                                decoration:
                                    task.done ? TextDecoration.lineThrough : null,
                              ),
                            ),
                            subtitle: task.note == null ? null : Text(task.note!),
                          ),
                        );
                      },
                    ),
          floatingActionButton: FloatingActionButton(
            onPressed: _openAddScreen,
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}

// شاشة إضافة مهمة: Form + TextEditingController + Navigator.pop بنتيجة.
class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final note = _noteController.text.trim();
    Navigator.pop(context, (
      title: _titleController.text.trim(),
      note: note.isEmpty ? null : note,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Task')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Title is required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: _save, child: const Text('Save')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
