import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/config/theme/app_theme.dart';

void main() {
  testWidgets('AppTheme builds valid light and dark MaterialApp shells', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        title: 'Grocery Planner',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: const Scaffold(body: Text('Grocery Planner')),
      ),
    );

    expect(find.text('Grocery Planner'), findsOneWidget);
  });
}
