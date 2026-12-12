import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:student_task_manager/main.dart';

void main() {
  testWidgets('opens the local dashboard without Firebase setup', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();

    await tester.pumpWidget(const StudentTaskManager());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Studyspace'), findsOneWidget);
    expect(find.textContaining(', Student'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('My Tasks'), findsOneWidget);
    expect(find.text('Setup needed'), findsNothing);
  });
}
