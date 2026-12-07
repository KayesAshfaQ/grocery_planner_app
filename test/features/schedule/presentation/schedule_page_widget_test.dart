import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/config/theme/app_theme.dart';
import 'package:grocery_planner_app/features/schedule/presentation/blocs/schedule_bloc.dart';
import 'package:grocery_planner_app/features/schedule/presentation/pages/schedule_page.dart';
import 'package:grocery_planner_app/features/schedule/presentation/widgets/schedule_form_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_schedule.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/shopping_list_picker_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:table_calendar/table_calendar.dart';

class MockScheduleBloc extends MockBloc<ScheduleEvent, ScheduleState>
    implements ScheduleBloc {}

void main() {
  late MockScheduleBloc mockScheduleBloc;

  setUp(() {
    mockScheduleBloc = MockScheduleBloc();
    const loadedState = ScheduleLoadedState(schedules: [], availableLists: []);
    when(() => mockScheduleBloc.state).thenReturn(loadedState);
    whenListen(
      mockScheduleBloc,
      Stream<ScheduleState>.value(loadedState),
      initialState: loadedState,
    );
  });

  Widget buildTestApp({required ThemeData theme, ThemeMode? themeMode}) {
    return MaterialApp(
      theme: theme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode ?? ThemeMode.light,
      builder: (context, child) {
        // ignore: deprecated_member_use
        return MaterialUiCompatibilityBridge(
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: BlocProvider<ScheduleBloc>.value(
        value: mockScheduleBloc,
        child: const SchedulePage(actions: []),
      ),
    );
  }

  testWidgets(
    'renders TableCalendar on Android in light theme and handles format and chevron taps without Material crash',
    (tester) async {
      await tester.pumpWidget(buildTestApp(theme: AppTheme.lightTheme));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(TableCalendar<PurchaseSchedule>), findsOneWidget);
      expect(find.text('Week'), findsOneWidget);

      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Month'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byIcon(Icons.chevron_left));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('renders TableCalendar cleanly in dark theme', (tester) async {
    await tester.pumpWidget(
      buildTestApp(theme: AppTheme.darkTheme, themeMode: ThemeMode.dark),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(TableCalendar<PurchaseSchedule>), findsOneWidget);
  });

  testWidgets(
    'SchedulePage uses NestedScrollView with floating/snap SliverAppBar and ScheduleFormBottomSheet uses ShoppingListPickerField',
    (tester) async {
      const loadedWithLists = ScheduleLoadedState(
        schedules: [],
        availableLists: [
          PurchaseList(id: 1, name: 'Weekly Market', isCompleted: false),
          PurchaseList(id: 2, name: 'Bulk Pantry', isCompleted: false),
        ],
      );
      when(() => mockScheduleBloc.state).thenReturn(loadedWithLists);
      whenListen(
        mockScheduleBloc,
        Stream<ScheduleState>.value(loadedWithLists),
        initialState: loadedWithLists,
      );

      await tester.pumpWidget(buildTestApp(theme: AppTheme.lightTheme));
      await tester.pumpAndSettle();

      final safeArea = tester.widget<SafeArea>(
        find
            .ancestor(
              of: find.byType(NestedScrollView),
              matching: find.byType(SafeArea),
            )
            .first,
      );
      expect(safeArea.top, isTrue);
      expect(safeArea.bottom, isFalse);

      expect(find.byType(NestedScrollView), findsOneWidget);
      final sliverAppBar = tester.widget<SliverAppBar>(
        find.byType(SliverAppBar),
      );
      expect(sliverAppBar.floating, isTrue);
      expect(sliverAppBar.snap, isTrue);
      expect(sliverAppBar.pinned, isFalse);
      expect(sliverAppBar.primary, isFalse);

      // Open ScheduleFormBottomSheet and verify ShoppingListPickerField works
      await tester.tap(find.text('Schedule Trip'));
      await tester.pumpAndSettle();

      expect(find.byType(ScheduleFormBottomSheet), findsOneWidget);
      expect(find.byType(ShoppingListPickerField), findsOneWidget);

      await tester.tap(find.byType(ShoppingListPickerField));
      await tester.pumpAndSettle();
      expect(find.byType(ShoppingListPickerBottomSheet), findsOneWidget);

      await tester.tap(find.text('Bulk Pantry'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(ShoppingListPickerField),
          matching: find.text('Bulk Pantry'),
        ),
        findsOneWidget,
      );
    },
  );
}
