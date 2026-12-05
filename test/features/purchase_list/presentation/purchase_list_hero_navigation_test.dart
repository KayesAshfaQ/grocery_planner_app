import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_planner_app/config/theme/app_theme.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list_editor/purchase_list_editor_bloc.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/pages/purchase_list_editor_page.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/widgets/purchase_list_card.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockPurchaseListEditorBloc
    extends MockBloc<PurchaseListEditorEvent, PurchaseListEditorState>
    implements PurchaseListEditorBloc {}

void main() {
  late MockPurchaseListEditorBloc mockEditorBloc;

  final sampleList = PurchaseList(
    id: 42,
    name: 'Weekly Market',
    budget: 120.0,
    currencySymbol: '\$',
    note: 'Fresh produce first',
    isCompleted: false,
    purchaseItems: const [
      PurchaseItem(
        id: 1,
        listId: 42,
        customName: 'Apples',
        quantity: 2,
        unitPrice: 5.0,
        isPurchased: true,
      ),
      PurchaseItem(
        id: 2,
        listId: 42,
        customName: 'Milk',
        quantity: 1,
        unitPrice: 3.5,
        isPurchased: false,
      ),
    ],
  );

  setUp(() async {
    await sl.reset();
    mockEditorBloc = MockPurchaseListEditorBloc();
    when(() => mockEditorBloc.state).thenReturn(
      PurchaseListEditorLoadedState(
        purchaseList: sampleList,
        categories: const [],
        catalogItems: const [],
      ),
    );
    when(() => mockEditorBloc.stream)
        .thenAnswer((_) => const Stream<PurchaseListEditorState>.empty());
  });

  tearDown(() async {
    await sl.reset();
  });

  Widget wrapWithTheme(Widget child) {
    return MaterialApp(theme: AppTheme.lightTheme, home: child);
  }

  group('PurchaseListCard Hero & PurchaseListEditorPage alignment', () {
    testWidgets('PurchaseListCard wraps card in Hero with id tag by default', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTheme(
          Scaffold(
            body: PurchaseListCard(purchaseList: sampleList, onEdit: () {}),
          ),
        ),
      );

      final heroFinder = find.byType(Hero);
      expect(heroFinder, findsOneWidget);
      final hero = tester.widget<Hero>(heroFinder);
      expect(hero.tag, 'purchase_list_card_42');
      expect(find.byIcon(Icons.more_vert_rounded), findsOneWidget);
    });

    testWidgets(
      'PurchaseListCard hides overflow menu and Hero when configured',
      (tester) async {
        await tester.pumpWidget(
          wrapWithTheme(
            Scaffold(
              body: PurchaseListCard(
                purchaseList: sampleList,
                enableHero: false,
                showOverflowMenu: false,
                onEdit: () {},
              ),
            ),
          ),
        );

        expect(find.byType(Hero), findsNothing);
        expect(find.byIcon(Icons.more_vert_rounded), findsNothing);
      },
    );

    testWidgets(
      'PurchaseListEditorPage renders Hero PurchaseListCard on frame 1 while loading when initialList is provided',
      (tester) async {
        when(() => mockEditorBloc.state)
            .thenReturn(PurchaseListEditorLoadingState());

        await tester.pumpWidget(
          wrapWithTheme(
            BlocProvider<PurchaseListEditorBloc>.value(
              value: mockEditorBloc,
              child: PurchaseListEditorPage(
                listId: 42,
                initialList: sampleList,
              ),
            ),
          ),
        );

        final heroFinder = find.byWidgetPredicate(
          (w) => w is Hero && w.tag == 'purchase_list_card_42',
        );
        expect(heroFinder, findsOneWidget);
        expect(find.byType(PurchaseListCard), findsOneWidget);
        expect(find.text('Fresh produce first'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );

    testWidgets(
      'PurchaseListEditorPage AppBar menu includes Edit List, Mark Purchased, and Delete List',
      (tester) async {
        await tester.pumpWidget(
          wrapWithTheme(
            BlocProvider<PurchaseListEditorBloc>.value(
              value: mockEditorBloc,
              child: PurchaseListEditorPage(
                listId: 42,
                initialList: sampleList,
              ),
            ),
          ),
        );

        await tester.tap(find.byIcon(Icons.more_vert_rounded));
        await tester.pumpAndSettle();

        expect(find.text('Edit List'), findsOneWidget);
        expect(find.text('Mark Purchased'), findsOneWidget);
        expect(find.text('Delete List'), findsOneWidget);
      },
    );

    testWidgets(
      'GoRouter navigation from PurchaseListCard to PurchaseListEditorPage preserves Hero tag',
      (tester) async {
        final router = GoRouter(
          initialLocation: '/purchase-list',
          routes: [
            GoRoute(
              path: '/purchase-list',
              builder: (context, state) => Scaffold(
                body: PurchaseListCard(
                  purchaseList: sampleList,
                  onPressed: () =>
                      context.go('/purchase-list/editor/42', extra: sampleList),
                ),
              ),
              routes: [
                GoRoute(
                  path: 'editor/:purchaseListId',
                  builder: (context, state) {
                    final extraList = state.extra as PurchaseList?;
                    return BlocProvider<PurchaseListEditorBloc>.value(
                      value: mockEditorBloc,
                      child: PurchaseListEditorPage(
                        listId: 42,
                        initialList: extraList,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        );

        await tester.pumpWidget(
          MaterialApp.router(theme: AppTheme.lightTheme, routerConfig: router),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Weekly Market'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));

        // During Hero flight, the Hero overlay is active and detail page is mounted.
        expect(find.byType(PurchaseListEditorPage), findsOneWidget);

        await tester.pumpAndSettle();
        expect(find.byType(PurchaseListEditorPage), findsOneWidget);
        expect(find.byType(PurchaseListCard), findsOneWidget);
        final heroFinder = find.byWidgetPredicate(
          (w) => w is Hero && w.tag == 'purchase_list_card_42',
        );
        expect(heroFinder, findsOneWidget);
      },
    );
  });
}
