import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/task_model.dart';
import '../services/app_exception.dart';
import '../services/task_service.dart';
import '../widgets/async_state.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';

enum _TaskSort { dueDate, priority }

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _service = TaskService();
  final _search = TextEditingController();
  late Stream<List<StudentTask>> _tasks;
  String? _subject;
  TaskCategory? _category;
  TaskStatus? _status;
  _TaskSort _sort = _TaskSort.dueDate;

  @override
  void initState() {
    super.initState();
    _tasks = _service.watchTasks();
    _search.addListener(_refresh);
  }

  @override
  void dispose() {
    _search
      ..removeListener(_refresh)
      ..dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _openEditor([StudentTask? task]) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddTaskScreen(task: task)),
    );
  }

  Future<void> _delete(StudentTask task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this task?'),
        content: Text('"${task.title}" will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _service.deleteTask(task.id);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(readableError(error))));
      }
    }
  }

  Future<void> _updateStatus(StudentTask task, TaskStatus status) async {
    try {
      await _service.updateTask(task.copyWith(status: status));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(readableError(error))));
      }
    }
  }

  void _showDetails(StudentTask task) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(task.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${task.subject} · ${task.category.label}'),
              const SizedBox(height: 12),
              Text(
                task.description.isEmpty
                    ? 'No description provided.'
                    : task.description,
              ),
              const SizedBox(height: 16),
              Text('Due ${DateFormat.yMMMMd().format(task.dueDate)}'),
              Text('Priority: ${task.priority.label}'),
              Text('Status: ${task.status.label}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton.tonal(
            onPressed: () {
              Navigator.pop(context);
              _openEditor(task);
            },
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  List<StudentTask> _filter(List<StudentTask> tasks) {
    final query = _search.text.trim().toLowerCase();
    final filtered = tasks.where((task) {
      return (query.isEmpty || task.title.toLowerCase().contains(query)) &&
          (_subject == null || task.subject == _subject) &&
          (_category == null || task.category == _category) &&
          (_status == null || task.status == _status);
    }).toList();
    filtered.sort((a, b) {
      if (_sort == _TaskSort.priority) {
        final priorityOrder = b.priority.index.compareTo(a.priority.index);
        if (priorityOrder != 0) return priorityOrder;
      }
      return a.dueDate.compareTo(b.dueDate);
    });
    return filtered;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My tasks')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _openEditor,
      icon: const Icon(Icons.add),
      label: const Text('New task'),
    ),
    body: StreamBuilder<List<StudentTask>>(
      stream: _tasks,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return AsyncState(
            error: snapshot.error!,
            onRetry: () => setState(() => _tasks = _service.watchTasks()),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final allTasks = snapshot.data!;
        final subjects = allTasks.map((task) => task.subject).toSet().toList()
          ..sort();
        final tasks = _filter(allTasks);
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
          children: [
            TextField(
              controller: _search,
              decoration: InputDecoration(
                hintText: 'Search tasks by title',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: _search.clear,
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _FilterDropdown<String?>(
                  label: 'Subject',
                  value: _subject,
                  options: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('All subjects'),
                    ),
                    ...subjects.map(
                      (item) =>
                          DropdownMenuItem(value: item, child: Text(item)),
                    ),
                  ],
                  onChanged: (value) => setState(() => _subject = value),
                ),
                _FilterDropdown<TaskCategory?>(
                  label: 'Category',
                  value: _category,
                  options: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('All categories'),
                    ),
                    ...TaskCategory.values.map(
                      (item) => DropdownMenuItem(
                        value: item,
                        child: Text(item.label),
                      ),
                    ),
                  ],
                  onChanged: (value) => setState(() => _category = value),
                ),
                _FilterDropdown<TaskStatus?>(
                  label: 'Status',
                  value: _status,
                  options: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('All statuses'),
                    ),
                    ...TaskStatus.values.map(
                      (item) => DropdownMenuItem(
                        value: item,
                        child: Text(item.label),
                      ),
                    ),
                  ],
                  onChanged: (value) => setState(() => _status = value),
                ),
                _FilterDropdown<_TaskSort>(
                  label: 'Sort',
                  value: _sort,
                  options: const [
                    DropdownMenuItem(
                      value: _TaskSort.dueDate,
                      child: Text('Due date'),
                    ),
                    DropdownMenuItem(
                      value: _TaskSort.priority,
                      child: Text('Priority'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _sort = value);
                  },
                ),
              ],
            ),
            const SizedBox(height: 17),
            Text(
              '${tasks.length} ${tasks.length == 1 ? 'task' : 'tasks'}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 10),
            if (tasks.isEmpty)
              const _EmptyTasks()
            else
              ...tasks.map(
                (task) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TaskCard(
                    task: task,
                    onTap: () => _showDetails(task),
                    onEdit: () => _openEditor(task),
                    onDelete: () => _delete(task),
                    onStatusChanged: (status) => _updateStatus(task, status),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _FilterDropdown<T> extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<DropdownMenuItem<T>> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButton<T>(
    value: value,
    hint: Text(label),
    underline: const SizedBox.shrink(),
    borderRadius: BorderRadius.circular(14),
    items: options,
    onChanged: onChanged,
  );
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 45),
    child: Column(
      children: [
        Icon(
          Icons.checklist_rounded,
          size: 46,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 12),
        Text(
          'No matching tasks',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        const Text('Try changing your filters or add a new task.'),
      ],
    ),
  );
}
