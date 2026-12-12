import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/task_model.dart';
import '../services/task_service.dart';
import '../utils/app_colors.dart';
import '../widgets/async_state.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    required this.fullName,
    required this.onShowTasks,
    super.key,
  });

  final String fullName;
  final VoidCallback onShowTasks;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _service = TaskService();
  late Stream<List<StudentTask>> _tasks;

  @override
  void initState() {
    super.initState();
    _tasks = _service.watchTasks();
  }

  Future<void> _addTask() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddTaskScreen()),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Studyspace'),
      actions: [
        IconButton(
          tooltip: 'Add task',
          onPressed: _addTask,
          icon: const Icon(Icons.add_circle_outline_rounded),
        ),
        const SizedBox(width: 8),
      ],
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
        final tasks = snapshot.data!;
        final pending = tasks
            .where((task) => task.status == TaskStatus.pending)
            .length;
        final inProgress = tasks
            .where((task) => task.status == TaskStatus.inProgress)
            .length;
        final completed = tasks
            .where((task) => task.status == TaskStatus.completed)
            .length;
        final upcomingTasks =
            tasks
                .where(
                  (task) =>
                      task.status != TaskStatus.completed &&
                      !DateUtils.dateOnly(task.dueDate)
                          .isBefore(DateUtils.dateOnly(DateTime.now())),
                )
                .toList()
              ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
        final upcoming = upcomingTasks.take(4).toList();
        final firstName = widget.fullName.trim().split(' ').first;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Text(
              'Good ${_greeting()}, $firstName',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 5),
            Text(
              DateFormat('EEEE, MMMM d').format(DateTime.now()),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            Card(
              color: Theme.of(context).colorScheme.primary,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'A little progress adds up.',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${tasks.length} total ${tasks.length == 1 ? 'task' : 'tasks'} to keep you moving.',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 15),
                          FilledButton.tonalIcon(
                            onPressed: _addTask,
                            icon: const Icon(Icons.add),
                            label: const Text('Add a task'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.auto_stories_rounded,
                      size: 52,
                      color: Colors.white70,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Your overview',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: MediaQuery.sizeOf(context).width > 650 ? 4 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.3,
              children: [
                DashboardCard(
                  label: 'Total tasks',
                  value: tasks.length,
                  icon: Icons.checklist_rounded,
                  color: AppColors.blue,
                ),
                DashboardCard(
                  label: 'Pending',
                  value: pending,
                  icon: Icons.hourglass_empty_rounded,
                  color: AppColors.orange,
                ),
                DashboardCard(
                  label: 'In progress',
                  value: inProgress,
                  icon: Icons.autorenew_rounded,
                  color: AppColors.blue,
                ),
                DashboardCard(
                  label: 'Completed',
                  value: completed,
                  icon: Icons.task_alt_rounded,
                  color: AppColors.green,
                ),
              ],
            ),
            const SizedBox(height: 23),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Upcoming deadlines',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  onPressed: widget.onShowTasks,
                  child: const Text('See all'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (upcoming.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(18),
                  child: Text(
                    'No upcoming deadlines. Enjoy the breathing room!',
                  ),
                ),
              )
            else
              ...upcoming.map(
                (task) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TaskCard(task: task),
                ),
              ),
          ],
        );
      },
    ),
  );

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }
}
