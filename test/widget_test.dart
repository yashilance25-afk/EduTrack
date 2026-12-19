
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:edutrack/widgets/common.dart';

void main() {
  group('EduTrack Custom Widget Tests', () {
    testWidgets('EntityCard displays title and subtitle',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EntityCard(
              title: 'Mathematics',
              subtitle: 'Semester 1',
            ),
          ),
        ),
      );

      expect(find.text('Mathematics'), findsOneWidget);
      expect(find.text('Semester 1'), findsOneWidget);
    });

    testWidgets('EntityCard edit and delete buttons work',
        (WidgetTester tester) async {
      var editCalled = false;
      var deleteCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EntityCard(
              title: 'Programming',
              onEdit: () {
                editCalled = true;
              },
              onDelete: () {
                deleteCalled = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byTooltip('Edit'));
      await tester.pump();

      expect(editCalled, isTrue);

      await tester.tap(find.byTooltip('Delete'));
      await tester.pump();

      expect(deleteCalled, isTrue);
    });
  });
}
