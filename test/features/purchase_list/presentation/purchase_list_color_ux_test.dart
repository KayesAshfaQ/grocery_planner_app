import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_theme.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/features/catalog/domain/usecases/get_catalog_items_usecase.dart';
import 'package:grocery_planner_app/features/category/domain/usecases/get_categories_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/add_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/get_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/remove_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/update_purchase_item_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/update_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_bloc.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/pages/purchase_list_editor_page.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/widgets/purchase_list_card.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_progress_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/toast/app_toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetPurchaseListUsecase extends Mock
    implements GetPurchaseListUsecase {}

class _MockGetCategoriesUsecase extends Mock implements GetCategoriesUsecase {}

class _MockGetCatalogItemsUsecase extends Mock
    implements GetCatalogItemsUsecase {}

class _MockAddPurchaseItemUsecase extends Mock
    implements AddPurchaseItemUsecase {}

class _MockUpdatePurchaseItemUsecase extends Mock
    implements UpdatePurchaseItemUsecase {}

class _MockUpdatePurchaseListUsecase extends Mock
    implements UpdatePurchaseListUsecase {}

class _MockRemovePurchaseItemUsecase extends Mock
    implements RemovePurchaseItemUsecase {}

class _MockAppEventBus extends Mock implements AppEventBus {}

void main() {
  group('PurchaseListCard semantic color roles', () {
    testWidgets(
      'uses info/warning/success status pills and distinct budget bar colors in Light and Dark themes',
      (tester) async {
        for (final entry in {
          Brightness.light: (AppTheme.lightTheme, AppSemanticColors.light),
          Brightness.dark: (AppTheme.darkTheme, AppSemanticColors.dark),
        }.entries) {
          final theme = entry.value.$1;
          final semantic = entry.value.$2;

          final toBuyList = PurchaseList(
            id: 1,
            name: 'Fresh Groceries',
            budget: 100.0,
            currencySymbol: '\$',
            isCompleted: false,
            purchaseItems: const [
              PurchaseItem(
                id: 1,
                listId: 1,
                customName: 'Milk',
                quantity: 1,
                unitPrice: 10,
                isPurchased: false,
              ),
            ],
          );

          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(body: PurchaseListCard(purchaseList: toBuyList)),
            ),
          );
          await tester.pumpAndSettle();

          final toBuyText = tester.widget<Text>(find.text('To Buy'));
          expect(toBuyText.style?.color, semantic.onInfoContainer);

          // Healthy spent (<80%) when an item is purchased -> In Progress & info budget bar
          final inProgressHealthy = toBuyList.copyWith(
            purchaseItems: const [
              PurchaseItem(
                id: 1,
                listId: 1,
                customName: 'Milk',
                quantity: 1,
                unitPrice: 28,
                isPurchased: true,
              ),
              PurchaseItem(
                id: 2,
                listId: 1,
                customName: 'Bread',
                quantity: 1,
                unitPrice: 10,
                isPurchased: false,
              ),
            ],
          );

          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: PurchaseListCard(purchaseList: inProgressHealthy),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final inProgressText = tester.widget<Text>(find.text('In Progress'));
          expect(inProgressText.style?.color, semantic.onWarningContainer);

          final spentText = tester.widget<Text>(find.text('\$28.00'));
          expect(spentText.style?.color, theme.colorScheme.onSurface);

          final progressBars = tester
              .widgetList<AppProgressBar>(find.byType(AppProgressBar))
              .toList();
          expect(progressBars[0].color, semantic.info);
          expect(progressBars[1].color, theme.colorScheme.primary);

          // Completed & over budget (>100%)
          final overBudgetCompleted = toBuyList.copyWith(
            isCompleted: true,
            purchaseItems: const [
              PurchaseItem(
                id: 1,
                listId: 1,
                customName: 'Oil',
                quantity: 1,
                unitPrice: 120,
                isPurchased: true,
              ),
            ],
          );

          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: PurchaseListCard(purchaseList: overBudgetCompleted),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final purchasedText = tester.widget<Text>(find.text('Purchased'));
          expect(purchasedText.style?.color, semantic.onSuccessContainer);

          final overBars = tester
              .widgetList<AppProgressBar>(find.byType(AppProgressBar))
              .toList();
          expect(overBars[0].color, semantic.overBudget);
          expect(overBars[1].color, semantic.success);
        }
      },
    );
  });

  group('PurchaseListEditorPage swipe action colors', () {
    testWidgets(
      'uses warning (amber-orange) for Mark Unpurchased and success (emerald) for Mark Purchased',
      (tester) async {
        for (final entry in {
          Brightness.light: (AppTheme.lightTheme, AppSemanticColors.light),
          Brightness.dark: (AppTheme.darkTheme, AppSemanticColors.dark),
        }.entries) {
          final theme = entry.value.$1;
          final semantic = entry.value.$2;

          final mockGetList = _MockGetPurchaseListUsecase();
          final mockGetCategories = _MockGetCategoriesUsecase();
          final mockGetCatalogs = _MockGetCatalogItemsUsecase();
          final mockAddItem = _MockAddPurchaseItemUsecase();
          final mockUpdateItem = _MockUpdatePurchaseItemUsecase();
          final mockUpdateList = _MockUpdatePurchaseListUsecase();
          final mockRemoveItem = _MockRemovePurchaseItemUsecase();
          final mockEventBus = _MockAppEventBus();
          final controller = StreamController<AppEvent>.broadcast();
          addTearDown(controller.close);
          when(() => mockEventBus.stream).thenAnswer((_) => controller.stream);

          final list = PurchaseList(
            id: 7,
            name: 'Weekly',
            currencySymbol: '\$',
            purchaseItems: const [
              PurchaseItem(
                id: 101,
                listId: 7,
                catalogId: 1,
                customName: 'Mustard Oil',
                quantity: 1,
                unitPrice: 300,
                isPurchased: true,
              ),
              PurchaseItem(
                id: 102,
                listId: 7,
                catalogId: 2,
                customName: 'Red Lentils',
                quantity: 1,
                unitPrice: 140,
                isPurchased: false,
              ),
            ],
          );

          when(() => mockGetList.byId(7)).thenAnswer((_) async => Right(list));
          when(() => mockGetCategories()).thenAnswer(
            (_) async => const Right([Category(id: 1, name: 'Lentils & Oil')]),
          );
          when(() => mockGetCatalogs()).thenAnswer(
            (_) async => const Right([
              CatalogItem(
                id: 1,
                name: 'Mustard Oil',
                category: Category(id: 1, name: 'Lentils & Oil'),
              ),
              CatalogItem(
                id: 2,
                name: 'Red Lentils',
                category: Category(id: 1, name: 'Lentils & Oil'),
              ),
            ]),
          );

          final bloc = PurchaseListEditorBloc(
            getPurchaseListUsecase: mockGetList,
            getCategoriesUsecase: mockGetCategories,
            getCatalogItemsUsecase: mockGetCatalogs,
            addPurchaseItemUsecase: mockAddItem,
            updatePurchaseItemUsecase: mockUpdateItem,
            updatePurchaseListUsecase: mockUpdateList,
            removePurchaseItemUsecase: mockRemoveItem,
            eventBus: mockEventBus,
          )..add(const LoadInitialDataEvent(id: 7));
          addTearDown(bloc.close);

          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: BlocProvider<PurchaseListEditorBloc>.value(
                value: bloc,
                child: const PurchaseListEditorPage(listId: 7),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final dismissibles = tester
              .widgetList<Dismissible>(find.byType(Dismissible))
              .toList();
          // Unpurchased items sort before purchased items
          final unpurchasedBg = dismissibles[0].background as Container;
          final purchasedBg = dismissibles[1].background as Container;

          expect(
            (unpurchasedBg.decoration as BoxDecoration).color,
            semantic.success,
          );
          expect(
            (purchasedBg.decoration as BoxDecoration).color,
            semantic.warning,
          );

          final unpurchasedRow = unpurchasedBg.child! as Row;
          final unpurchasedIcon = unpurchasedRow.children
              .whereType<Icon>()
              .first;
          final unpurchasedText = unpurchasedRow.children
              .whereType<Text>()
              .first;
          expect(unpurchasedIcon.color, semantic.onSuccess);
          expect(unpurchasedText.data, 'Mark Purchased');
          expect(unpurchasedText.style?.color, semantic.onSuccess);

          final purchasedRow = purchasedBg.child! as Row;
          final purchasedIcon = purchasedRow.children.whereType<Icon>().first;
          final purchasedText = purchasedRow.children.whereType<Text>().first;
          expect(purchasedIcon.color, semantic.onWarning);
          expect(purchasedText.data, 'Mark Unpurchased');
          expect(purchasedText.style?.color, semantic.onWarning);
        }
      },
    );
  });

  group('AppToast Material 3 inverseSurface styling', () {
    testWidgets('uses inverseSurface and semantic icon accents', (
      tester,
    ) async {
      final theme = AppTheme.lightTheme;
      const semantic = AppSemanticColors.light;

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  TextButton(
                    onPressed: () => AppToast.showSuccess(context, 'Saved'),
                    child: const Text('Success'),
                  ),
                  TextButton(
                    onPressed: () => AppToast.showWarning(context, 'Warned'),
                    child: const Text('Warning'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Success'));
      await tester.pump();
      final successSnackBar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(successSnackBar.backgroundColor, theme.colorScheme.inverseSurface);
      final successIcon = tester.widget<Icon>(
        find.byIcon(Icons.check_circle_rounded),
      );
      expect(successIcon.color, semantic.snackBarSuccessAccent);

      await tester.tap(find.text('Warning'));
      await tester.pump();
      final warningSnackBar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(warningSnackBar.backgroundColor, theme.colorScheme.inverseSurface);
      final warningIcon = tester.widget<Icon>(
        find.byIcon(Icons.warning_rounded),
      );
      expect(warningIcon.color, semantic.snackBarWarningAccent);
    });
  });
}
