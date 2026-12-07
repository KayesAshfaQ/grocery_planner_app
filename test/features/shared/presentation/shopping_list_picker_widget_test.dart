import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/config/theme/app_theme.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/shopping_list_picker_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const activeList = PurchaseList(
    id: 1,
    name: 'Weekly Market',
    isCompleted: false,
    purchaseItems: [
      PurchaseItem(
        id: 10,
        listId: 1,
        customName: 'Milk',
        quantity: 2,
        isPurchased: false,
      ),
      PurchaseItem(
        id: 11,
        listId: 1,
        customName: 'Eggs',
        quantity: 12,
        isPurchased: false,
      ),
    ],
  );
  const completedList = PurchaseList(
    id: 2,
    name: 'Last Month Trip',
    isCompleted: true,
    purchaseItems: [],
  );

  testWidgets(
    'ShoppingListPickerField displays selected list metadata and selects via searchable ShoppingListPickerBottomSheet',
    (tester) async {
      PurchaseList? selected = activeList;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: ShoppingListPickerField(
                    lists: const [activeList, completedList],
                    selectedList: selected,
                    alreadyContainsItemListIds: const {1},
                    onChanged: (next) => setState(() => selected = next),
                  ),
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('Target Shopping List'), findsOneWidget);
      expect(find.text('Weekly Market'), findsOneWidget);
      expect(find.text('2 items · Active'), findsOneWidget);

      await tester.tap(find.byType(ShoppingListPickerField));
      await tester.pumpAndSettle();

      expect(find.text('Choose Shopping List'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Purchased'), findsOneWidget);
      expect(find.text('Already in list'), findsOneWidget);

      // Search filters to Last Month Trip inside the sheet
      await tester.enterText(find.byType(TextField).last, 'Month');
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(ShoppingListPickerBottomSheet),
          matching: find.text('Weekly Market'),
        ),
        findsNothing,
      );
      expect(find.text('Last Month Trip'), findsOneWidget);

      await tester.tap(find.text('Last Month Trip'));
      await tester.pumpAndSettle();

      expect(selected, equals(completedList));
      expect(find.text('Last Month Trip'), findsOneWidget);
      expect(find.text('0 items · Purchased'), findsOneWidget);
    },
  );

  testWidgets(
    'ShoppingListPickerBottomSheet supports inline + Create New List and empty-search quick create',
    (tester) async {
      PurchaseList? selected = activeList;
      final lists = <PurchaseList>[activeList];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: ShoppingListPickerField(
                    lists: lists,
                    selectedList: selected,
                    onChanged: (next) => setState(() => selected = next),
                    onCreateNewList: (name) async {
                      final created = PurchaseList(
                        id: 99,
                        name: name,
                        isCompleted: false,
                        purchaseItems: const [],
                      );
                      setState(() {
                        lists.insert(0, created);
                        selected = created;
                      });
                      return created;
                    },
                  ),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ShoppingListPickerField));
      await tester.pumpAndSettle();

      // Open inline creation card
      await tester.tap(find.text('+ Create New List'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'New List Name'),
        'Party Supplies',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();

      expect(selected?.id, 99);
      expect(selected?.name, 'Party Supplies');

      // Reopen and verify empty-search quick create CTA
      await tester.tap(find.byType(ShoppingListPickerField));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Bakery Run');
      await tester.pumpAndSettle();

      expect(find.text('Create "Bakery Run"'), findsOneWidget);
      await tester.tap(find.text('Create "Bakery Run"'));
      await tester.pumpAndSettle();

      expect(selected?.name, 'Bakery Run');
    },
  );
}
