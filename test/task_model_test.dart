import 'package:flutter_test/flutter_test.dart';
import 'package:student_task_manager/models/task_model.dart';

void main() {
  test('task fields round-trip using the local JSON representation', () {
    final dueDate = DateTime(2026, 12, 20, 9);
    final createdAt = DateTime(2026, 12, 1, 12);
    final task = StudentTask(
      id: 'task-1',
      title: 'Read chapter 4',
      description: 'Review sections one to three',
      subject: 'History',
      category: TaskCategory.assignments,
      dueDate: DateTime(2026, 12, 20, 9),
      priority: TaskPriority.high,
      status: TaskStatus.inProgress,
      createdAt: DateTime(2026, 12, 1, 12),
    );

    final saved = task.toMap();
    final restored = StudentTask.fromMap(saved);

    expect(saved['dueDate'], isA<String>());
    expect(restored.title, 'Read chapter 4');
    expect(restored.subject, 'History');
    expect(restored.category, TaskCategory.assignments);
    expect(restored.priority, TaskPriority.high);
    expect(restored.status, TaskStatus.inProgress);
    expect(restored.dueDate, dueDate);
    expect(restored.createdAt, createdAt);
  });

  test('copyWith updates selected fields and preserves task identity', () {
    final task = StudentTask(
      id: 'task-1',
      title: 'Quiz',
      description: '',
      subject: 'Math',
      category: TaskCategory.quizzes,
      dueDate: DateTime(2026, 12, 20),
      priority: TaskPriority.medium,
      status: TaskStatus.pending,
      createdAt: DateTime(2026, 12, 1),
    );

    final updated = task.copyWith(status: TaskStatus.completed);

    expect(updated.status, TaskStatus.completed);
    expect(updated.id, task.id);
    expect(updated.title, task.title);
    expect(updated.createdAt, task.createdAt);
  });
}
