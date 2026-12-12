// table_calendar still depends on Flutter's legacy Material library.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy_material;
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/task_model.dart';
import '../services/task_service.dart';
import '../widgets/async_state.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final _service = TaskService();
  late Stream<List<StudentTask>> _tasks;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tasks = _service.watchTasks();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Calendar')),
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
        final selectedTasks =
            tasks
                .where((task) => isSameDay(task.dueDate, _selectedDay))
                .toList()
              ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: legacy_material.Material(
                  color: Colors.transparent,
                  child: TableCalendar<StudentTask>(
                    firstDay: DateTime.utc(2000, 1, 1),
                    lastDay: DateTime.utc(2100, 12, 31),
                    focusedDay: _focusedDay,
                    selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
                    eventLoader: (day) => tasks
                        .where((task) => isSameDay(task.dueDate, day))
                        .toList(),
                    calendarFormat: CalendarFormat.month,
                    startingDayOfWeek: StartingDayOfWeek.monday,
                    onDaySelected: (selected, focused) => setState(() {
                      _selectedDay = selected;
                      _focusedDay = focused;
                    }),
                    onPageChanged: (focused) =>
                        setState(() => _focusedDay = focused),
                    calendarStyle: CalendarStyle(
                      markerDecoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      todayDecoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary
                            .withValues(alpha: .25),
                        shape: BoxShape.circle,
                      ),
                      selectedDecoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    headerStyle: const HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              DateFormat('EEEE, MMMM d').format(_selectedDay),
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            if (selectedTasks.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(18),
                  child: Text('Nothing scheduled for this day.'),
                ),
              )
            else
              ...selectedTasks.map(
                (task) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TaskCard(task: task),
                ),
              ),
          ],
        );
      },
    ),
    floatingActionButton: FloatingActionButton(
      tooltip: 'Add a task',
      onPressed: () => Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const AddTaskScreen()),
      ),
      child: const Icon(Icons.add),
    ),
  );
}
