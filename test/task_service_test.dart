import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:student_task_manager/models/task_model.dart';
import 'package:student_task_manager/services/task_service.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('tasks persist locally and can be updated and deleted', () async {
    final service = TaskService();
    final task = StudentTask(
      id: '',
      title: 'Read chapter 4',
      description: '',
      subject: 'History',
      category: TaskCategory.assignments,
      dueDate: DateTime(2026, 12, 20),
      priority: TaskPriority.high,
      status: TaskStatus.pending,
      createdAt: DateTime(2026, 12, 1),
    );

    await service.addTask(task);
    final savedTask = (await TaskService().watchTasks().first).single;
    expect(savedTask.title, 'Read chapter 4');
    expect(savedTask.id, isNotEmpty);

    await TaskService().updateTask(
      savedTask.copyWith(status: TaskStatus.completed),
    );
    expect(
      (await TaskService().watchTasks().first).single.status,
      TaskStatus.completed,
    );

    await service.deleteTask(savedTask.id);
    expect(await TaskService().watchTasks().first, isEmpty);
  });
}
