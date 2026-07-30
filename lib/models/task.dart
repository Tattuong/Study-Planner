enum TaskPriority { low, medium, high }

class StudyTask {
  final String id;
  final String title;
  final String? description;
  final String? courseId;
  final DateTime dueDate;
  final bool isCompleted;
  final TaskPriority priority;
  final bool hasReminder;
  final DateTime? reminderAt;
  final DateTime createdAt;

  const StudyTask({
    required this.id,
    required this.title,
    this.description,
    this.courseId,
    required this.dueDate,
    this.isCompleted = false,
    this.priority = TaskPriority.medium,
    this.hasReminder = false,
    this.reminderAt,
    required this.createdAt,
  });

  StudyTask copyWith({
    String? title,
    String? description,
    String? courseId,
    DateTime? dueDate,
    bool? isCompleted,
    TaskPriority? priority,
    bool? hasReminder,
    DateTime? reminderAt,
  }) =>
      StudyTask(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        courseId: courseId ?? this.courseId,
        dueDate: dueDate ?? this.dueDate,
        isCompleted: isCompleted ?? this.isCompleted,
        priority: priority ?? this.priority,
        hasReminder: hasReminder ?? this.hasReminder,
        reminderAt: reminderAt ?? this.reminderAt,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'courseId': courseId,
        'dueDate': dueDate.toIso8601String(),
        'isCompleted': isCompleted,
        'priority': priority.index,
        'hasReminder': hasReminder,
        'reminderAt': reminderAt?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory StudyTask.fromJson(Map<String, dynamic> json) => StudyTask(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        courseId: json['courseId'] as String?,
        dueDate: DateTime.parse(json['dueDate'] as String),
        isCompleted: json['isCompleted'] as bool? ?? false,
        priority: TaskPriority.values[json['priority'] as int? ?? 1],
        hasReminder: json['hasReminder'] as bool? ?? false,
        reminderAt: json['reminderAt'] != null ? DateTime.parse(json['reminderAt'] as String) : null,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
