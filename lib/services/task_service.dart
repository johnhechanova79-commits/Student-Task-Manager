import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/task_model.dart';
import 'app_exception.dart';

class TaskService {
  static const _tasksKey = 'studentTasks';
  static final _preferences = SharedPreferencesAsync();
  static final _changes = StreamController<List<StudentTask>>.broadcast();
  static Future<void> _writeQueue = Future<void>.value();

  Stream<List<StudentTask>> watchTasks() => Stream.multi((controller) {
    var loaded = false;
    var cancelled = false;
    final pendingChanges = <List<StudentTask>>[];
    final subscription = _changes.stream.listen((tasks) {
      if (loaded) {
        controller.add(tasks);
      } else {
        pendingChanges.add(tasks);
      }
    }, onError: controller.addError);
    controller.onCancel = () {
      cancelled = true;
      return subscription.cancel();
    };
    _loadTasks().then(
      (tasks) {
        if (cancelled) return;
        controller.add(tasks);
        loaded = true;
        for (final update in pendingChanges) {
          controller.add(update);
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!cancelled) controller.addError(error, stackTrace);
      },
    );
  });

  Future<void> addTask(StudentTask task) => _serialize(() async {
    final tasks = await _loadTasks();
    final newTask = _copyWithId(
      task,
      '${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 32)}',
    );
    await _saveTasks([...tasks, newTask]);
  });

  Future<void> updateTask(StudentTask task) => _serialize(() async {
    final tasks = await _loadTasks();
    final index = tasks.indexWhere((item) => item.id == task.id);
    if (index < 0) throw const AppException('This task no longer exists.');
    tasks[index] = task;
    await _saveTasks(tasks);
  });

  Future<void> deleteTask(String taskId) => _serialize(() async {
    final tasks = await _loadTasks();
    final remaining = tasks.where((task) => task.id != taskId).toList();
    if (remaining.length == tasks.length) {
      throw const AppException('This task no longer exists.');
    }
    await _saveTasks(remaining);
  });

  Future<List<StudentTask>> _loadTasks() async {
    final encoded = await _preferences.getString(_tasksKey);
    if (encoded == null) return [];
    final decoded = jsonDecode(encoded);
    if (decoded is! List) {
      throw const FormatException('Saved tasks are not in a valid format.');
    }
    return decoded
        .map(
          (item) => StudentTask.fromMap(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<void> _saveTasks(List<StudentTask> tasks) async {
    await _preferences.setString(
      _tasksKey,
      jsonEncode(tasks.map((task) => task.toMap()).toList()),
    );
    _changes.add(List.unmodifiable(tasks));
  }

  Future<void> _serialize(Future<void> Function() operation) {
    final result = Completer<void>();
    _writeQueue = _writeQueue.then((_) async {
      try {
        await operation();
        result.complete();
      } catch (error, stackTrace) {
        result.completeError(error, stackTrace);
      }
    });
    return result.future;
  }

  StudentTask _copyWithId(StudentTask task, String id) => StudentTask(
    id: id,
    title: task.title,
    description: task.description,
    subject: task.subject,
    category: task.category,
    dueDate: task.dueDate,
    priority: task.priority,
    status: task.status,
    createdAt: task.createdAt,
  );
}
