import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/remove_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list/purchase_list_bloc.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/pages/purchase_list_editor_page.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/widgets/purchase_list_card.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/widgets/purchase_list_form_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_empty_state.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/context_menu.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/dialogs/delete_confirmation_dialog.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/settings_action_button.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/toast/app_toast.dart';

class PurchaseListPage extends StatefulWidget {
  const PurchaseListPage({super.key});

  /// Route path for this page
  static const String routePath = '/purchase-list';

  /// Factory method that creates the page wrapped with necessary BlocProviders
  static Widget create() {
    return BlocProvider(
      create: (_) => sl<PurchaseListBloc>()..add(GetAllPurchaseItemsEvent()),
      child: const PurchaseListPage(),
    );
  }

  @override
  State<PurchaseListPage> createState() => _PurchaseListPageState();
}

class _PurchaseListPageState extends State<PurchaseListPage> {
  int _selectedSegment = 0; // 0 = To Buy, 1 = Purchased

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: UserSettingsService.instance.currencyNotifier,
      builder: (context, _, __) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Shopping Lists'),
            actions: const [SettingsActionButton()],
          ),
          body: BlocBuilder<PurchaseListBloc, PurchaseListState>(
            builder: (context, state) {
              final allLists = state is PurchaseListLoadedState
                  ? state.items
                  : const <PurchaseList>[];
              final activeCount = allLists
                  .where((l) => l.isCompleted != true)
                  .length;
              final completedCount = allLists
                  .where((l) => l.isCompleted == true)
                  .length;

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageHorizontal,
                      AppSpacing.xs,
                      AppSpacing.pageHorizontal,
                      AppSpacing.sm,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<int>(
                        segments: [
                          ButtonSegment<int>(
                            value: 0,
                            icon: const Icon(
                              Icons.shopping_cart_outlined,
                              size: 18,
                            ),
                            label: Text('To Buy ($activeCount)'),
                          ),
                          ButtonSegment<int>(
                            value: 1,
                            icon: const Icon(
                              Icons.check_circle_outline,
                              size: 18,
                            ),
                            label: Text('Purchased ($completedCount)'),
                          ),
                        ],
                        selected: {_selectedSegment},
                        onSelectionChanged: (selection) {
                          setState(() => _selectedSegment = selection.first);
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: _PurchaseListContent(
                      isPurchased: _selectedSegment == 1,
                    ),
                  ),
                ],
              );
            },
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'purchase_list_fab',
            onPressed: () => PurchaseListFormBottomSheet.showAdd(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New List'),
          ),
        );
      },
    );
  }
}

class _PurchaseListContent extends StatelessWidget {
  final bool isPurchased;

  const _PurchaseListContent({required this.isPurchased});

  void _showEditBottomSheet(BuildContext context, PurchaseList list) {
    PurchaseListFormBottomSheet.showEdit(context, list);
  }

  Future<void> _showDeleteConfirmation(
    BuildContext context,
    PurchaseList list,
  ) async {
    final listId = list.id;
    if (listId == null) return;

    final bloc = context.read<PurchaseListBloc>();
    int linkedScheduleCount = 0;

    if (sl.isRegistered<RemovePurchaseListUsecase>()) {
      final countResult = await sl<RemovePurchaseListUsecase>()
          .getLinkedScheduleCount(listId);
      countResult.fold((_) {}, (count) => linkedScheduleCount = count);
    }

    if (!context.mounted) return;

    final listName = list.name?.trim().isNotEmpty == true
        ? '"${list.name}"'
        : 'this shopping list';
    final warningSuffix = linkedScheduleCount > 0
        ? '\n\nThis will also remove $linkedScheduleCount linked shopping ${linkedScheduleCount == 1 ? 'trip' : 'trips'} and cancel ${linkedScheduleCount == 1 ? 'its' : 'their'} reminders.'
        : '\n\nAll items inside this list will be permanently deleted.';

    final shouldDelete = await DeleteConfirmationDialog.show(
      context,
      title: 'Delete Shopping List',
      content: 'Are you sure you want to delete $listName?$warningSuffix',
    );

    if (shouldDelete == true) {
      bloc.add(RemovePurchaseListEvent(id: listId));
    }
  }

  void _togglePurchaseStatus(BuildContext context, PurchaseList list) {
    final bloc = context.read<PurchaseListBloc>();
    final nextCompleted = !(list.isCompleted ?? false);
    final updatedList = list.copyWith(isCompleted: nextCompleted);
    bloc.add(UpdatePurchaseListEvent(item: updatedList));

    if (nextCompleted && list.purchaseItems.isEmpty) {
      AppToast.showWarning(
        context,
        'Marked as purchased (no items added yet)',
        actionLabel: 'Undo',
        onAction: () {
          if (!bloc.isClosed) {
            bloc.add(
              UpdatePurchaseListEvent(item: list.copyWith(isCompleted: false)),
            );
          }
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<PurchaseListBloc, PurchaseListState>(
      builder: (context, state) {
        if (state is PurchaseListLoadingState) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is PurchaseListLoadedState) {
          final items = state.items
              .where((item) => (item.isCompleted ?? false) == isPurchased)
              .toList();

          if (items.isEmpty) {
            return AppEmptyState(
              icon: isPurchased
                  ? Icons.receipt_long_outlined
                  : Icons.shopping_bag_outlined,
              title: isPurchased
                  ? 'No completed lists yet'
                  : 'No active shopping lists',
              description: isPurchased
                  ? 'Completed shopping trips will appear here for quick reference.'
                  : 'Create a grocery list with a budget and add items from your catalog.',
              actionLabel: isPurchased ? null : 'Create List',
              onAction: isPurchased
                  ? null
                  : () => PurchaseListFormBottomSheet.showAdd(context),
            );
          }

          return ListView.separated(
            padding: AppEdgeInsets.listWithFab,
            itemCount: items.length,
            separatorBuilder: (_, __) => AppGap.hMd,
            itemBuilder: (context, index) {
              final listItem = items[index];
              return ContextMenu(
                items: [
                  ContextMenuItem(
                    label: 'Edit',
                    icon: Icons.edit_outlined,
                    onTap: () => _showEditBottomSheet(context, listItem),
                  ),
                  ContextMenuItem(
                    label: isPurchased ? 'Move to To Buy' : 'Mark Purchased',
                    icon: isPurchased
                        ? Icons.undo_rounded
                        : Icons.check_circle_outline,
                    onTap: () => _togglePurchaseStatus(context, listItem),
                  ),
                  ContextMenuItem(
                    label: 'Delete',
                    icon: Icons.delete_outline,
                    color: theme.colorScheme.error,
                    onTap: () => _showDeleteConfirmation(context, listItem),
                  ),
                ],
                child: PurchaseListCard(
                  purchaseList: listItem,
                  onPressed: () {
                    context.go(
                      '${PurchaseListPage.routePath}/${PurchaseListEditorPage.routePath}/${listItem.id}',
                      extra: listItem,
                    );
                  },
                  onEdit: () => _showEditBottomSheet(context, listItem),
                  onMarkPurchased: () =>
                      _togglePurchaseStatus(context, listItem),
                  onDelete: () => _showDeleteConfirmation(context, listItem),
                ),
              );
            },
          );
        } else if (state is PurchaseListErrorState) {
          return Center(
            child: Padding(
              padding: AppEdgeInsets.allXl,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 56,
                    color: theme.colorScheme.error,
                  ),
                  AppGap.hLg,
                  Text(
                    'Error: ${state.message}',
                    style: theme.textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  AppGap.hLg,
                  FilledButton.icon(
                    onPressed: () {
                      context.read<PurchaseListBloc>().add(
                        GetAllPurchaseItemsEvent(),
                      );
                    },
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Try Again'),
                  ),
                ],
              ),
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
