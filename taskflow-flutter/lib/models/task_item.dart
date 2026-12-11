enum TaskPriority { low, medium, high }
enum TaskFilter { all, active, completed }

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.category,
    required this.priority,
    this.note = '',
    this.isCompleted = false,
  });

  final int id;
  final String title;
  final String category;
  final TaskPriority priority;
  final String note;
  final bool isCompleted;

  TaskItem copyWith({
    String? title,
    String? category,
    TaskPriority? priority,
    String? note,
    bool? isCompleted,
  }) {
    return TaskItem(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      note: note ?? this.note,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
