// نموذج المهمة (Model) — يوضح: classes, final fields, null safety, copyWith.
class Task {
  final int id;
  final String title;
  final String? note; // nullable: الملاحظة اختيارية (Null Safety)
  final bool done;

  const Task({
    required this.id,
    required this.title,
    this.note,
    this.done = false,
  });

  Task copyWith({String? title, String? note, bool? done}) {
    return Task(
      id: id,
      title: title ?? this.title,
      note: note ?? this.note,
      done: done ?? this.done,
    );
  }
}
