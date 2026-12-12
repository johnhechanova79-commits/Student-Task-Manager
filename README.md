# Student Task Manager

A local-only Flutter planner for students. It opens directly to the dashboard
and saves tasks, your name, and appearance preference on the device. It does
not require Firebase, an account, or an internet connection.

## Requirements

- Flutter stable and Dart (the project uses Dart 3.14 or newer).
- Android Studio with Android API 23 or newer, or Xcode/iOS 15 or newer.

## Run the app

From the project directory:

```powershell
flutter pub get
flutter run
```

No Firebase project, configuration file, or credentials are needed.

## Features

- Dashboard with task totals, status counts, and upcoming deadlines.
- Add, edit, view, complete, and delete school tasks.
- Search by title; filter by subject, category, and status; sort by due date or
  priority.
- Monthly calendar with tasks shown on their due dates.
- Update your local profile name and save a dark appearance preference.
- Task data and profile preferences persist locally on this device.

## Data and privacy

Tasks and preferences are stored on the device using SharedPreferences. There
is no sign-in, cloud backup, or synchronization between devices. Uninstalling
the app or clearing its storage may delete saved tasks.

## Project structure

```text
lib/
  main.dart
  models/
    task_model.dart
    user_model.dart
  screens/
    add_task_screen.dart
    calendar_screen.dart
    dashboard_screen.dart
    profile_screen.dart
    tasks_screen.dart
  services/
    app_exception.dart
    preferences_service.dart
    task_service.dart
  utils/
    app_colors.dart
    app_theme.dart
  widgets/
    async_state.dart
    custom_button.dart
    dashboard_card.dart
    task_card.dart
```

## Check the project

```powershell
flutter analyze
flutter test
```
