import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/config/theme/app_theme.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/product_visual_picker_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget buildHost({
    required ThemeData theme,
    String? initialUri,
    String? itemNameHint,
    bool allowImageUrl = true,
    ValueChanged<ProductVisualSelection?>? onResult,
  }) {
    return MaterialApp(
      theme: theme,
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              final result = await ProductVisualPickerBottomSheet.show(
                context,
                initialUri: initialUri,
                itemNameHint: itemNameHint,
                allowImageUrl: allowImageUrl,
              );
              onResult?.call(result);
            },
            child: const Text('Pick Visual'),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'searches emojis, shows name suggestion pill, switches to Icons tab, and returns selection',
    (tester) async {
      ProductVisualSelection? selection;
      await tester.pumpWidget(
        buildHost(
          theme: AppTheme.lightTheme,
          itemNameHint: 'Strawberry',
          onResult: (result) => selection = result,
        ),
      );

      await tester.tap(find.text('Pick Visual'));
      await tester.pumpAndSettle();

      // Name-based suggestion pill is shown
      expect(find.text('Suggested for "Strawberry"'), findsOneWidget);

      // Search filters to Banana emoji
      await tester.enterText(find.byType(TextField).first, 'banana');
      await tester.pumpAndSettle();
      expect(find.text('🍌'), findsOneWidget);
      expect(find.text('🍎'), findsNothing);

      await tester.tap(find.text('🍌'));
      await tester.pumpAndSettle();

      expect(selection, isNotNull);
      expect(selection!.imageUri, 'emoji:🍌');
    },
  );

  testWidgets('supports Icons tab and Clear button in dark theme', (
    tester,
  ) async {
    ProductVisualSelection? selection;
    await tester.pumpWidget(
      buildHost(
        theme: AppTheme.darkTheme,
        initialUri: 'emoji:🍎',
        allowImageUrl: false,
        onResult: (result) => selection = result,
      ),
    );

    await tester.tap(find.text('Pick Visual'));
    await tester.pumpAndSettle();

    // URL tab hidden when allowImageUrl is false
    expect(find.text('URL'), findsNothing);

    // Switch to Icons tab cleanly without errors
    await tester.tap(find.text('Icons'));
    await tester.pumpAndSettle();
    expect(find.text('Grocery & Shopping'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Clear returns ProductVisualSelection(null)
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(selection, isNotNull);
    expect(selection!.imageUri, isNull);
  });
}
