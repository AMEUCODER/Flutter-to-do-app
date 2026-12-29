import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_01/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Add, complete, and delete a task', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Empty state is shown initially.
    expect(find.text('No tasks yet. Add one above!'), findsOneWidget);

    // Add a task.
    await tester.enterText(find.byType(TextField), 'Buy milk');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('1 left'), findsOneWidget);
    expect(find.text('No tasks yet. Add one above!'), findsNothing);

    // Mark the task as done.
    final checkboxFinder = find.byType(Checkbox);
    expect(tester.widget<Checkbox>(checkboxFinder).value, isFalse);

    await tester.tap(checkboxFinder);
    await tester.pumpAndSettle();

    expect(tester.widget<Checkbox>(checkboxFinder).value, isTrue);
    expect(find.text('0 left'), findsOneWidget);
    expect(find.text('Clear done'), findsOneWidget);

    // Delete the task.
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(find.text('Buy milk'), findsNothing);
    expect(find.text('No tasks yet. Add one above!'), findsOneWidget);
  });

  testWidgets('Filter tasks and clear completed', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Add two tasks.
    await tester.enterText(find.byType(TextField), 'Task 1');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Task 2');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('2 left'), findsOneWidget);

    // Complete only Task 1.
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text('1 left'), findsOneWidget);

    // Filter by Active -> only Task 2 visible.
    await tester.tap(find.text('Active'));
    await tester.pumpAndSettle();
    expect(find.text('Task 1'), findsNothing);
    expect(find.text('Task 2'), findsOneWidget);

    // Filter by Done -> only Task 1 visible.
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Task 1'), findsOneWidget);
    expect(find.text('Task 2'), findsNothing);

    // Clear done -> Task 1 removed, back to All shows Task 2 only.
    await tester.tap(find.text('Clear done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();

    expect(find.text('Task 1'), findsNothing);
    expect(find.text('Task 2'), findsOneWidget);
    expect(find.text('1 left'), findsOneWidget);
  });

  testWidgets('Narrow screen does not overflow and meets a11y guidelines',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Narrow screen task');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    } finally {
      handle.dispose();
    }
  });
}
