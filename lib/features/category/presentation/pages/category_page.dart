import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/features/category/presentation/blocs/category_bloc.dart';
import 'package:grocery_planner_app/features/category/presentation/widgets/categories_tab_view.dart';
import 'package:grocery_planner_app/features/category/presentation/widgets/category_form_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/settings_action_button.dart';

/// Standalone Category route wrapper reusing [CategoriesTabView].
class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key});

  /// Route path for this page
  static const String routePath = '/categories';

  /// Factory method that creates the page wrapped with [CategoryBloc]
  static Widget create() {
    return BlocProvider(
      create: (_) => sl<CategoryBloc>()..add(LoadCategoriesEvent()),
      child: const CategoryPage(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: const [
          SettingsActionButton(),
        ],
      ),
      body: const CategoriesTabView(),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'category_fab',
        onPressed: () => CategoryFormBottomSheet.showAdd(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Category'),
      ),
    );
  }
}
