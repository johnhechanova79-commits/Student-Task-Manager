import 'package:material_ui/material_ui.dart';

import 'models/user_model.dart';
import 'screens/calendar_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/tasks_screen.dart';
import 'services/preferences_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StudentTaskManager());
}

class StudentTaskManager extends StatefulWidget {
  const StudentTaskManager({super.key});

  @override
  State<StudentTaskManager> createState() => _StudentTaskManagerState();
}

class _StudentTaskManagerState extends State<StudentTaskManager> {
  final _preferences = PreferencesService();
  late final Future<void> _loadPreferences;
  bool _darkMode = false;
  String _fullName = 'Student';

  @override
  void initState() {
    super.initState();
    _loadPreferences = _load();
  }

  Future<void> _load() async {
    _darkMode = await _preferences.loadDarkMode();
    _fullName = await _preferences.loadProfileName();
  }

  Future<void> _setDarkMode(bool value) async {
    await _preferences.saveDarkMode(value);
    if (mounted) setState(() => _darkMode = value);
  }

  Future<void> _setName(String value) async {
    await _preferences.saveProfileName(value);
    if (mounted) setState(() => _fullName = value);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _loadPreferences,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return _buildApp(
          home: Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load preferences: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        );
      }
      if (snapshot.connectionState != ConnectionState.done) {
        return _buildApp(
          home: const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
        );
      }
      return _buildApp(
        home: _MainShell(
          fullName: _fullName,
          darkMode: _darkMode,
          onThemeChanged: _setDarkMode,
          onNameChanged: _setName,
        ),
      );
    },
  );

  Widget _buildApp({required Widget home}) => MaterialApp(
    title: 'Studyspace',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
    // table_calendar still imports the legacy Flutter Material library.
    // ignore: deprecated_member_use
    builder: (_, child) => MaterialUiCompatibilityBridge(child: child!),
    home: home,
  );
}

class _MainShell extends StatefulWidget {
  const _MainShell({
    required this.fullName,
    required this.darkMode,
    required this.onThemeChanged,
    required this.onNameChanged,
  });

  final String fullName;
  final bool darkMode;
  final Future<void> Function(bool) onThemeChanged;
  final Future<void> Function(String) onNameChanged;

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        fullName: widget.fullName,
        onShowTasks: () => setState(() => _selectedIndex = 1),
      ),
      const TasksScreen(),
      const CalendarScreen(),
      ProfileScreen(
        profile: UserProfile(fullName: widget.fullName),
        darkMode: widget.darkMode,
        onThemeChanged: widget.onThemeChanged,
        onNameChanged: widget.onNameChanged,
      ),
    ];
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist_rounded),
            label: 'My Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
