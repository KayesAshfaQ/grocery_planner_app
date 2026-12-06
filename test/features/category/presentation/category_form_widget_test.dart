import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/config/theme/app_theme.dart';
import 'package:grocery_planner_app/features/category/presentation/blocs/category_bloc.dart';
import 'package:grocery_planner_app/features/category/presentation/widgets/category_form_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockCategoryBloc extends MockBloc<CategoryEvent, CategoryState>
    implements CategoryBloc {}

void main() {
  late MockCategoryBloc mockCategoryBloc;

  setUp(() {
    mockCategoryBloc = MockCategoryBloc();
    final loadedState = CategoryLoaded(const []);
    when(() => mockCategoryBloc.state).thenReturn(loadedState);
    whenListen(
      mockCategoryBloc,
      Stream<CategoryState>.value(loadedState),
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
      home: Scaffold(
        body: BlocProvider<CategoryBloc>.value(
          value: mockCategoryBloc,
          child: SingleChildScrollView(child: CategoryFormBottomSheet.forAdd()),
        ),
      ),
    );
  }

  testWidgets(
    'opens ProductVisualPickerBottomSheet without errors in light theme',
    (tester) async {
      await tester.pumpWidget(buildTestApp(theme: AppTheme.lightTheme));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Select Icon'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Choose Visual'), findsOneWidget);
      expect(find.text('URL'), findsNothing);

      await tester.tap(find.text('🍎'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('🍎'), findsOneWidget);
    },
  );

  testWidgets(
    'opens ProductVisualPickerBottomSheet without errors in dark theme',
    (tester) async {
      await tester.pumpWidget(
        buildTestApp(theme: AppTheme.darkTheme, themeMode: ThemeMode.dark),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Select Icon'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Choose Visual'), findsOneWidget);

      await tester.tap(find.text('Icons'));
      await tester.pumpAndSettle();
      expect(find.text('Grocery & Shopping'), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );
}
