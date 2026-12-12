enum TaskCategory {
  assignments('Assignments'),
  projects('Projects'),
  quizzes('Quizzes'),
  examinations('Examinations'),
  research('Research'),
  otherActivities('Other Activities');

  const TaskCategory(this.label);
  final String label;

  static TaskCategory fromValue(Object? value) => TaskCategory.values
      .firstWhere((item) => item.label == value, orElse: () => otherActivities);
}

enum TaskPriority {
  low('Low'),
  medium('Medium'),
  high('High');

  const TaskPriority(this.label);
  final String label;

  static TaskPriority fromValue(Object? value) => TaskPriority.values
      .firstWhere((item) => item.label == value, orElse: () => medium);
}

enum TaskStatus {
  pending('Pending'),
  inProgress('In Progress'),
  completed('Completed');

  const TaskStatus(this.label);
  final String label;

  static TaskStatus fromValue(Object? value) => TaskStatus.values.firstWhere(
    (item) => item.label == value,
    orElse: () => pending,
  );
}

class StudentTask {
  const StudentTask({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.category,
    required this.dueDate,
    required this.priority,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final String subject;
  final TaskCategory category;
  final DateTime dueDate;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime createdAt;

  factory StudentTask.fromMap(Map<String, dynamic> data) {
    return StudentTask(
      id: data['taskId'] as String? ?? '',
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      subject: data['subject'] as String? ?? '',
      category: TaskCategory.fromValue(data['category']),
      dueDate: _dateFrom(data['dueDate']),
      priority: TaskPriority.fromValue(data['priority']),
      status: TaskStatus.fromValue(data['status']),
      createdAt: _dateFrom(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
    'taskId': id,
    'title': title.trim(),
    'description': description.trim(),
    'subject': subject.trim(),
    'category': category.label,
    'dueDate': dueDate.toIso8601String(),
    'priority': priority.label,
    'status': status.label,
    'createdAt': createdAt.toIso8601String(),
  };

  StudentTask copyWith({
    String? title,
    String? description,
    String? subject,
    TaskCategory? category,
    DateTime? dueDate,
    TaskPriority? priority,
    TaskStatus? status,
  }) => StudentTask(
    id: id,
    title: title ?? this.title,
    description: description ?? this.description,
    subject: subject ?? this.subject,
    category: category ?? this.category,
    dueDate: dueDate ?? this.dueDate,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    createdAt: createdAt,
  );

  static DateTime _dateFrom(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.parse(value);
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}
