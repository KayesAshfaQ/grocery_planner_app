import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/config/theme/app_theme.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/category.dart';
import 'package:grocery_planner_app/features/shared/presentation/utils/catalog_search_utils.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_filter_chip_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_progress_bar.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppProgressBar', () {
    testWidgets(
      'clamps out-of-range values, respects custom dimensions, and exposes semantics in light and dark themes',
      (tester) async {
        for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: const Scaffold(
                body: Column(
                  children: [
                    AppProgressBar(
                      value: -0.5,
                      width: 120,
                      height: 8,
                      semanticsLabel: 'Low clamped',
                    ),
                    AppProgressBar.compact(
                      value: 1.4,
                      width: 90,
                      semanticsLabel: 'High clamped',
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final lowBar = tester.getSize(find.bySemanticsLabel('Low clamped'));
          expect(lowBar.width, 120);
          expect(lowBar.height, 8);
          expect(
            tester.getSemantics(find.bySemanticsLabel('Low clamped')).value,
            '0%',
          );

          final highBar = tester.getSize(find.bySemanticsLabel('High clamped'));
          expect(highBar.width, 90);
          expect(highBar.height, 6);
          expect(
            tester.getSemantics(find.bySemanticsLabel('High clamped')).value,
            '100%',
          );
        }
      },
    );
  });

  group('CatalogSearchUtils', () {
    const dairy = Category(id: 1, name: 'Dairy');
    const bakery = Category(id: 2, name: 'Bakery');
    const oils = Category(id: 3, name: 'Lentils & Oil');

    const items = [
      CatalogItem(
        id: 10,
        name: 'Whole Milk',
        defaultUnit: 'L',
        category: dairy,
      ),
      CatalogItem(
        id: 11,
        name: 'Mustard Oil',
        defaultUnit: 'L',
        category: oils,
      ),
      CatalogItem(
        id: 12,
        name: 'Oil-free Crackers',
        defaultUnit: 'pack',
        category: bakery,
      ),
    ];

    test('returns empty list for blank query', () {
      expect(
        CatalogSearchUtils.findMatchingCategoryIds(
          query: '   ',
          categories: const [dairy, bakery, oils],
          catalogItems: items,
        ),
        isEmpty,
      );
    });

    test('ranks direct category-name matches ahead of item-derived category matches and deduplicates', () {
      final result = CatalogSearchUtils.findMatchingCategoryIds(
        query: 'oil',
        categories: const [dairy, bakery, oils],
        catalogItems: items,
      );

      // 'Lentils & Oil' directly matches 'oil' so it comes first, followed by 'Bakery' via 'Oil-free Crackers'.
      expect(result, [3, 2]);
    });

    test('supports unit matching when includeUnitMatch is true', () {
      final result = CatalogSearchUtils.findMatchingCategoryIds(
        query: 'pack',
        categories: const [dairy, bakery, oils],
        catalogItems: items,
        includeUnitMatch: true,
      );
      expect(result, [2]);
    });
  });

  group('AppFilterChipBar highlighting & positioning', () {
    final items = <AppFilterChipItem<int?>>[
      const AppFilterChipItem<int?>(value: null, label: 'All'),
      const AppFilterChipItem<int?>(value: 1, label: 'Dairy'),
      const AppFilterChipItem<int?>(value: 2, label: 'Bakery'),
      const AppFilterChipItem<int?>(value: 3, label: 'Lentils & Oil'),
    ];

    testWidgets(
      'keeps selectedValue intact, highlights matched chip with primary border, and places it right of All when All is selected',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: AppFilterChipBar<int?>(
                items: items,
                selectedValue: null,
                highlightedValues: const [3],
                onSelected: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final chipFinder = find.byType(FilterChip);
        expect(chipFinder, findsNWidgets(4));

        // Expected visual order: All (selected), Lentils & Oil (highlighted), Dairy, Bakery
        final chips = tester.widgetList<FilterChip>(chipFinder).toList();
        expect((chips[0].label as Text).data, 'All');
        expect(chips[0].selected, isTrue);

        expect((chips[1].label as Text).data, 'Lentils & Oil');
        expect(chips[1].selected, isFalse);
        expect(chips[1].side?.color, AppTheme.lightTheme.colorScheme.primary);
        expect(chips[1].side?.width, 1.75);

        expect((chips[2].label as Text).data, 'Dairy');
        expect((chips[3].label as Text).data, 'Bakery');
      },
    );

    testWidgets(
      'places highlighted chip immediately to the right of a non-All selected chip',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: AppFilterChipBar<int?>(
                items: items,
                selectedValue: 1,
                highlightedValues: const [3],
                onSelected: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final chips = tester
            .widgetList<FilterChip>(find.byType(FilterChip))
            .toList();
        // Expected visual order: All, Dairy (selected), Lentils & Oil (highlighted), Bakery
        expect((chips[0].label as Text).data, 'All');
        expect((chips[1].label as Text).data, 'Dairy');
        expect(chips[1].selected, isTrue);
        expect((chips[2].label as Text).data, 'Lentils & Oil');
        expect(chips[2].selected, isFalse);
        expect(chips[2].side?.width, 1.75);
        expect((chips[3].label as Text).data, 'Bakery');
      },
    );

    testWidgets(
      'preserves horizontal scroll position when tapping a far-right chip without search highlights',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final manyItems = <AppFilterChipItem<int?>>[
          const AppFilterChipItem<int?>(value: null, label: 'All'),
          for (var i = 1; i <= 10; i++)
            AppFilterChipItem<int?>(value: i, label: 'Category $i'),
        ];

        int? selected;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: StatefulBuilder(
              builder: (context, setState) {
                return Scaffold(
                  body: AppFilterChipBar<int?>(
                    items: manyItems,
                    selectedValue: selected,
                    highlightedValues: const [],
                    onSelected: (val) => setState(() => selected = val),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final scrollableFinder = find.byType(Scrollable);
        await tester.scrollUntilVisible(
          find.text('Category 10'),
          200,
          scrollable: scrollableFinder,
        );
        await tester.pumpAndSettle();

        final lastChip = find.widgetWithText(FilterChip, 'Category 10');
        expect(lastChip, findsOneWidget);
        final scrollableBefore = tester.state<ScrollableState>(
          scrollableFinder,
        );
        final offsetBefore = scrollableBefore.position.pixels;
        expect(offsetBefore, greaterThan(0));

        await tester.tap(lastChip);
        await tester.pumpAndSettle();

        expect(selected, 10);
        final offsetAfter = scrollableBefore.position.pixels;
        expect(offsetAfter, closeTo(offsetBefore, 1.0));
        expect(lastChip, findsOneWidget);
      },
    );
  });
}
