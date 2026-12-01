import 'package:material_ui/material_ui.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/core/extensions/datetime_extension.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:intl/intl.dart';

/// Modern Material 3 card displaying a [PurchaseList] with item progress,
/// budget utilization bar, status pill, and quick overflow actions.
class PurchaseListCard extends StatelessWidget {
  final PurchaseList purchaseList;
  final VoidCallback? onPressed;
  final VoidCallback? onMarkPurchased;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const PurchaseListCard({
    super.key,
    required this.purchaseList,
    this.onPressed,
    this.onMarkPurchased,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final symbol = purchaseList.currencySymbol?.trim().isNotEmpty == true
        ? purchaseList.currencySymbol!
        : UserSettingsService.instance.defaultCurrency;
    final currencyFormat = NumberFormat.currency(
      symbol: symbol,
      decimalDigits: 2,
    );

    final items = purchaseList.purchaseItems;
    final totalItems = items.length;
    final purchasedItems = items.where((item) => item.isPurchased).length;
    final itemProgress = totalItems > 0 ? purchasedItems / totalItems : 0.0;

    final purchasedSpent = items
        .where((item) => item.isPurchased && item.unitPrice != null)
        .fold<double>(
          0.0,
          (sum, item) => sum + (item.unitPrice! * item.quantity),
        );
    final unpurchasedEstimated = items
        .where((item) => !item.isPurchased && item.unitPrice != null)
        .fold<double>(
          0.0,
          (sum, item) => sum + (item.unitPrice! * item.quantity),
        );
    final totalEstimated = purchasedSpent + unpurchasedEstimated;

    final budget = purchaseList.budget;
    final hasBudget = budget != null && budget > 0;
    final budgetRatio = hasBudget ? purchasedSpent / budget : 0.0;

    final isCompleted = purchaseList.isCompleted == true;
    final isInProgress = !isCompleted && purchasedItems > 0;

    final Color statusColor;
    final Color statusBg;
    final String statusLabel;
    if (isCompleted) {
      statusColor = semantic.success;
      statusBg = semantic.successContainer;
      statusLabel = 'Purchased';
    } else if (isInProgress) {
      statusColor = semantic.warning;
      statusBg = semantic.warningContainer;
      statusLabel = 'In Progress';
    } else {
      statusColor = theme.colorScheme.primary;
      statusBg = theme.colorScheme.primaryContainer;
      statusLabel = 'To Buy';
    }

    Color budgetColor = semantic.success;
    if (budgetRatio > 1.0) {
      budgetColor = semantic.overBudget;
    } else if (budgetRatio >= 0.8) {
      budgetColor = semantic.warning;
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isCompleted
                          ? Icons.check_circle_outline_rounded
                          : Icons.shopping_bag_outlined,
                      color: statusColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          purchaseList.name?.trim().isNotEmpty == true
                              ? purchaseList.name!
                              : 'Unnamed List',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            decoration: isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          purchaseList.createdAt != null
                              ? purchaseList.createdAt!.relativeTime
                              : 'Ready to shop',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: semantic.subtleText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (onEdit != null ||
                      onDelete != null ||
                      onMarkPurchased != null)
                    PopupMenuButton<String>(
                      tooltip: 'List actions',
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        Icons.more_vert_rounded,
                        color: semantic.subtleText,
                      ),
                      onSelected: (value) {
                        if (value == 'edit') {
                          onEdit?.call();
                        } else if (value == 'toggle') {
                          onMarkPurchased?.call();
                        } else if (value == 'delete') {
                          onDelete?.call();
                        }
                      },
                      itemBuilder: (context) => [
                        if (onEdit != null)
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined, size: 18),
                                SizedBox(width: 10),
                                Text('Edit List'),
                              ],
                            ),
                          ),
                        if (onMarkPurchased != null)
                          PopupMenuItem(
                            value: 'toggle',
                            child: Row(
                              children: [
                                Icon(
                                  isCompleted
                                      ? Icons.undo_rounded
                                      : Icons.check_circle_outline_rounded,
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  isCompleted
                                      ? 'Move to To Buy'
                                      : 'Mark Purchased',
                                ),
                              ],
                            ),
                          ),
                        if (onDelete != null)
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: theme.colorScheme.error,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Delete List',
                                  style: TextStyle(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    totalItems == 0
                        ? 'No items added yet'
                        : '$purchasedItems of $totalItems ${totalItems == 1 ? 'item' : 'items'} bought',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: semantic.subtleText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (purchasedSpent > 0)
                    Text(
                      currencyFormat.format(purchasedSpent),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  else if (unpurchasedEstimated > 0)
                    Text(
                      'Est. ${currencyFormat.format(totalEstimated)}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: semantic.subtleText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: itemProgress,
                  minHeight: 6,
                  backgroundColor: semantic.mutedSurface,
                  valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                ),
              ),
              if (hasBudget) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Budget: ${currencyFormat.format(budget)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: semantic.subtleText,
                      ),
                    ),
                    Text(
                      budgetRatio > 1.0
                          ? 'Over by ${currencyFormat.format(purchasedSpent - budget)}'
                          : '${(budgetRatio * 100).toStringAsFixed(0)}% used',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: budgetColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: budgetRatio.clamp(0.0, 1.0),
                    minHeight: 5,
                    backgroundColor: budgetColor.withValues(alpha: 0.14),
                    valueColor: AlwaysStoppedAnimation<Color>(budgetColor),
                  ),
                ),
              ],
              if (purchaseList.note != null &&
                  purchaseList.note!.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  purchaseList.note!.trim(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: semantic.subtleText,
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
