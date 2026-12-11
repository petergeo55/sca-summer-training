import 'package:flutter/material.dart';

import 'data/task_store.dart';
import 'models/task_item.dart';

const _ink = Color(0xFF192F3D);
const _teal = Color(0xFF1E6D68);
const _page = Color(0xFFF4F7F8);
const _muted = Color(0xFF71808A);

void main() => runApp(const TaskFlowApp());

class TaskFlowApp extends StatelessWidget {
  const TaskFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _page,
        colorScheme: ColorScheme.fromSeed(seedColor: _teal),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(backgroundColor: _page, foregroundColor: _ink),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE6EBEE))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: _teal, width: 1.5)),
        ),
      ),
      home: const TaskHomePage(),
    );
  }
}

class TaskHomePage extends StatefulWidget {
  const TaskHomePage({super.key});

  @override
  State<TaskHomePage> createState() => _TaskHomePageState();
}

class _TaskHomePageState extends State<TaskHomePage> {
  late final TaskStore _store;

  @override
  void initState() {
    super.initState();
    _store = TaskStore();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _showAddTask() async {
    final draft = await showModalBottomSheet<_TaskDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddTaskSheet(),
    );
    if (draft == null || !mounted) return;
    _store.addTask(
      title: draft.title,
      note: draft.note,
      category: draft.category,
      priority: draft.priority,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task added to your list.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final tasks = _store.visibleTasks;
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(color: _teal, borderRadius: BorderRadius.circular(15)),
                            child: const Icon(Icons.checklist_rounded, color: Colors.white, size: 27),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('TASKFLOW', style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 2.1, fontWeight: FontWeight.w800)),
                                SizedBox(height: 2),
                                Text('My workspace', style: TextStyle(color: _ink, fontSize: 21, fontWeight: FontWeight.w800)),
                              ],
                            ),
                          ),
                          Container(
                            width: 42, height: 42,
                            decoration: const BoxDecoration(color: Color(0xFFE4EFED), shape: BoxShape.circle),
                            child: const Icon(Icons.person_outline_rounded, color: _teal),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Text('Make room for', style: TextStyle(fontSize: 27, height: 1.15, fontWeight: FontWeight.w800, color: _ink)),
                      const Text('what matters.', style: TextStyle(fontSize: 27, height: 1.15, fontWeight: FontWeight.w800, color: _teal)),
                      const SizedBox(height: 18),
                      _ProgressCard(completed: _store.completedCount, total: _store.tasks.length, progress: _store.progress),
                      const SizedBox(height: 25),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Your tasks', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: _ink)),
                          Text('${_store.pendingCount} remaining', style: const TextStyle(color: _muted, fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 13),
                      _FilterRow(current: _store.filter, onChanged: _store.setFilter),
                      const SizedBox(height: 14),
                      if (tasks.isEmpty)
                        const _EmptyState()
                      else
                        ...tasks.map((task) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _TaskCard(
                                task: task,
                                onToggle: () => _store.toggleTask(task.id),
                                onDelete: () => _store.deleteTask(task.id),
                              ),
                            )),
                      const SizedBox(height: 8),
                      const Text('A simple planner for study, projects and daily life.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: _muted)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: _showAddTask,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add a new task', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      style: FilledButton.styleFrom(backgroundColor: _teal, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.completed, required this.total, required this.progress});
  final int completed;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(colors: [Color(0xFF174F50), Color(0xFF25766D)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        boxShadow: const [BoxShadow(color: Color(0x221C5552), blurRadius: 18, offset: Offset(0, 9))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [Icon(Icons.auto_awesome_rounded, color: Color(0xFFBFE3D9), size: 19), SizedBox(width: 7), Text('YOUR MOMENTUM', style: TextStyle(color: Color(0xFFCBE5E0), fontSize: 10, letterSpacing: 1.7, fontWeight: FontWeight.w800))]),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('$completed', style: const TextStyle(color: Colors.white, fontSize: 38, height: 1, fontWeight: FontWeight.w800)),
            Padding(padding: const EdgeInsets.only(left: 7, bottom: 4), child: Text('of $total tasks done', style: const TextStyle(color: Color(0xFFD8EBE7), fontSize: 13))),
            const Spacer(),
            Text('${(progress * 100).round()}%', style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 15),
          ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress, minHeight: 7, backgroundColor: const Color(0x557FC1B5), valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFE4C27A)))),
          const SizedBox(height: 11),
          const Text('Small steps add up to meaningful progress.', style: TextStyle(color: Color(0xFFD8EBE7), fontSize: 11)),
        ],
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.current, required this.onChanged});
  final TaskFilter current;
  final ValueChanged<TaskFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _FilterChip(label: 'All', selected: current == TaskFilter.all, onTap: () => onChanged(TaskFilter.all)),
        const SizedBox(width: 8),
        _FilterChip(label: 'Active', selected: current == TaskFilter.active, onTap: () => onChanged(TaskFilter.active)),
        const SizedBox(width: 8),
        _FilterChip(label: 'Completed', selected: current == TaskFilter.completed, onTap: () => onChanged(TaskFilter.completed)),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 5),
          decoration: BoxDecoration(color: selected ? _ink : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: selected ? _ink : const Color(0xFFE3E9EC))),
          child: Text(label, style: TextStyle(color: selected ? Colors.white : _muted, fontSize: 11, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onToggle, required this.onDelete});
  final TaskItem task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final color = _priorityColor(task.priority);
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        padding: const EdgeInsets.only(right: 20), alignment: Alignment.centerRight,
        decoration: BoxDecoration(color: const Color(0xFFB84D4D), borderRadius: BorderRadius.circular(17)),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: Container(
        padding: const EdgeInsets.fromLTRB(13, 14, 13, 13),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFE7ECEE))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 24, height: 24, margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(shape: BoxShape.circle, color: task.isCompleted ? _teal : Colors.white, border: Border.all(color: task.isCompleted ? _teal : const Color(0xFFC9D2D7), width: 1.5)),
              child: task.isCompleted ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(task.title, style: TextStyle(color: task.isCompleted ? _muted : _ink, fontSize: 13, fontWeight: FontWeight.w700, decoration: task.isCompleted ? TextDecoration.lineThrough : null)),
            if (task.note.isNotEmpty) ...[const SizedBox(height: 4), Text(task.note, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 11))],
            const SizedBox(height: 9),
            Wrap(spacing: 6, runSpacing: 4, children: [
              _Tag(text: task.category, color: const Color(0xFFEAF2F2), textColor: _teal),
              _Tag(text: _priorityLabel(task.priority), color: color.withOpacity(0.12), textColor: color),
            ]),
          ])),
          const SizedBox(width: 5),
          const Icon(Icons.drag_indicator_rounded, color: Color(0xFFB7C1C6), size: 20),
        ]),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.color, required this.textColor});
  final String text;
  final Color color;
  final Color textColor;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(7)), child: Text(text, style: TextStyle(color: textColor, fontSize: 9, fontWeight: FontWeight.w700)));
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE5EBEE))), child: const Column(children: [Icon(Icons.inbox_outlined, size: 34, color: _muted), SizedBox(height: 8), Text('Nothing here yet', style: TextStyle(fontWeight: FontWeight.w800, color: _ink)), SizedBox(height: 4), Text('Add a task or choose another filter.', textAlign: TextAlign.center, style: TextStyle(color: _muted, fontSize: 12))]));
}

class _TaskDraft {
  const _TaskDraft({required this.title, required this.category, required this.priority, this.note = ''});
  final String title;
  final String note;
  final String category;
  final TaskPriority priority;
}

class _AddTaskSheet extends StatefulWidget {
  const _AddTaskSheet();
  @override
  State<_AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<_AddTaskSheet> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _note = TextEditingController();
  String _category = 'Study';
  TaskPriority _priority = TaskPriority.medium;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _TaskDraft(title: _title.text.trim(), note: _note.text.trim(), category: _category, priority: _priority));
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 22),
        decoration: const BoxDecoration(color: _page, borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
        child: SingleChildScrollView(child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: const Color(0xFFD4DDE1), borderRadius: BorderRadius.circular(8)))),
          const SizedBox(height: 20),
          const Text('Create a task', style: TextStyle(color: _ink, fontSize: 23, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          const Text('Break your next goal into a small action.', style: TextStyle(color: _muted, fontSize: 12)),
          const SizedBox(height: 20),
          const Text('TASK TITLE', style: TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
          const SizedBox(height: 7),
          TextFormField(controller: _title, autofocus: true, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(hintText: 'e.g. Complete project report'), validator: (value) => value == null || value.trim().isEmpty ? 'Please enter a task title.' : null),
          const SizedBox(height: 14),
          const Text('NOTE (OPTIONAL)', style: TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
          const SizedBox(height: 7),
          TextFormField(controller: _note, maxLines: 2, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(hintText: 'Add a little context')),
          const SizedBox(height: 14),
          const Text('CATEGORY', style: TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
          const SizedBox(height: 7),
          DropdownButtonFormField<String>(value: _category, decoration: const InputDecoration(), items: const ['Study', 'Project', 'Personal', 'Work'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (value) { if (value != null) setState(() => _category = value); }),
          const SizedBox(height: 14),
          const Text('PRIORITY', style: TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
          const SizedBox(height: 7),
          Wrap(spacing: 8, children: TaskPriority.values.map((priority) => ChoiceChip(label: Text(_priorityLabel(priority)), selected: _priority == priority, onSelected: (_) => setState(() => _priority = priority))).toList()),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 52, child: FilledButton(onPressed: _save, style: FilledButton.styleFrom(backgroundColor: _teal, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), child: const Text('Save task', style: TextStyle(fontWeight: FontWeight.w800)))),
        ])),
      ),
    );
  }
}

Color _priorityColor(TaskPriority priority) => switch (priority) {
  TaskPriority.low => const Color(0xFF527B5D),
  TaskPriority.medium => const Color(0xFFB27A2F),
  TaskPriority.high => const Color(0xFFB64D50),
};

String _priorityLabel(TaskPriority priority) => switch (priority) {
  TaskPriority.low => 'Low priority',
  TaskPriority.medium => 'Medium priority',
  TaskPriority.high => 'High priority',
};
