import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/core/extensions/datetime_extension.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/utils/price_input_utils.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_progress_bar.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Modern single-surface Material 3 card displaying a [PurchaseList] with
/// full-width budget/spend progress, inline item progress, status pill, and
/// overflow actions.
class PurchaseListCard extends StatelessWidget {
  final PurchaseList purchaseList;
  final VoidCallback? onPressed;
  final VoidCallback? onMarkPurchased;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool enableHero;
  final String? heroTag;
  final bool showOverflowMenu;

  const PurchaseListCard({
    super.key,
    required this.purchaseList,
    this.onPressed,
    this.onMarkPurchased,
    this.onEdit,
    this.onDelete,
    this.enableHero = true,
    this.heroTag,
    this.showOverflowMenu = true,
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
          (sum, item) =>
              sum +
              PriceInputUtils.totalPriceFromUnit(
                item.unitPrice!,
                item.quantity,
              ),
        );
    final unpurchasedEstimated = items
        .where((item) => !item.isPurchased && item.unitPrice != null)
        .fold<double>(
          0.0,
          (sum, item) =>
              sum +
              PriceInputUtils.totalPriceFromUnit(
                item.unitPrice!,
                item.quantity,
              ),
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
      statusColor = semantic.onSuccessContainer;
      statusBg = semantic.successContainer;
      statusLabel = 'Purchased';
    } else if (isInProgress) {
      statusColor = semantic.onWarningContainer;
      statusBg = semantic.warningContainer;
      statusLabel = 'In Progress';
    } else {
      statusColor = semantic.onInfoContainer;
      statusBg = semantic.infoContainer;
      statusLabel = 'To Buy';
    }

    final Color budgetBarColor;
    final Color budgetTextColor;
    final Color budgetPercentColor;
    if (budgetRatio > 1.0) {
      budgetBarColor = semantic.overBudget;
      budgetTextColor = semantic.overBudget;
      budgetPercentColor = semantic.overBudget;
    } else if (budgetRatio >= 0.8) {
      budgetBarColor = semantic.warning;
      budgetTextColor = semantic.warning;
      budgetPercentColor = semantic.warning;
    } else {
      budgetBarColor = semantic.info;
      budgetTextColor = theme.colorScheme.onSurface;
      budgetPercentColor = semantic.subtleText;
    }

    final allItemsBought = totalItems > 0 && purchasedItems == totalItems;
    final itemProgressColor = (isCompleted || allItemsBought)
        ? semantic.success
        : theme.colorScheme.primary;
    final itemIconColor = allItemsBought
        ? semantic.success
        : semantic.subtleText;
    final itemCountColor = allItemsBought
        ? semantic.success
        : theme.colorScheme.onSurface;

    final itemsSummaryLabel = totalItems == 0
        ? 'No items added yet'
        : '$purchasedItems of $totalItems ${totalItems == 1 ? 'item' : 'items'} bought';

    final card = Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isCompleted
                          ? Icons.check_circle_outline_rounded
                          : Icons.shopping_bag_outlined,
                      color: statusColor,
                      size: 20,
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
                  const SizedBox(width: 8),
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
                  if (showOverflowMenu &&
                      (onEdit != null ||
                          onDelete != null ||
                          onMarkPurchased != null))
                    PopupMenuButton<String>(
                      tooltip: 'List actions',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: Icon(
                        Icons.more_vert_rounded,
                        size: 20,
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
              Divider(
                height: 22,
                thickness: 1,
                color: semantic.cardBorder.withValues(alpha: 0.7),
              ),
              if (hasBudget) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            purchasedSpent > 0
                                ? currencyFormat.format(purchasedSpent)
                                : (unpurchasedEstimated > 0
                                      ? 'Est. ${currencyFormat.format(totalEstimated)}'
                                      : currencyFormat.format(0)),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: purchasedSpent > 0
                                  ? budgetTextColor
                                  : semantic.subtleText,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'of ${currencyFormat.format(budget)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: semantic.subtleText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      budgetRatio > 1.0
                          ? 'Over by ${currencyFormat.format(purchasedSpent - budget)}'
                          : '${(budgetRatio * 100).toStringAsFixed(0)}% used',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: budgetPercentColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                AppProgressBar(
                  value: budgetRatio,
                  height: 6,
                  color: budgetBarColor,
                  useTintedTrack: true,
                  semanticsLabel: 'Budget used progress',
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.checklist_rounded,
                            size: 15,
                            color: itemIconColor,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              itemsSummaryLabel,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: semantic.subtleText,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    AppProgressBar.compact(
                      width: 68,
                      height: 6,
                      value: itemProgress,
                      color: itemProgressColor,
                      useTintedTrack: true,
                      semanticsLabel: 'Items bought progress',
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$purchasedItems/$totalItems',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: itemCountColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.account_balance_wallet_outlined,
                            size: 15,
                            color: semantic.subtleText,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              purchasedSpent > 0
                                  ? currencyFormat.format(purchasedSpent)
                                  : (unpurchasedEstimated > 0
                                        ? 'Est. ${currencyFormat.format(totalEstimated)}'
                                        : 'No prices yet'),
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: purchasedSpent > 0
                                    ? theme.colorScheme.onSurface
                                    : semantic.subtleText,
                                fontWeight: purchasedSpent > 0
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'No budget set',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: semantic.subtleText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.checklist_rounded,
                            size: 15,
                            color: itemIconColor,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              itemsSummaryLabel,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: semantic.subtleText,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$purchasedItems/$totalItems',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: itemCountColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                AppProgressBar(
                  value: itemProgress,
                  height: 6,
                  color: itemProgressColor,
                  useTintedTrack: true,
                  semanticsLabel: 'Items bought progress',
                ),
              ],
              if (purchaseList.note != null &&
                  purchaseList.note!.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.notes_rounded,
                        size: 14,
                        color: semantic.subtleText,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        purchaseList.note!.trim(),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: semantic.subtleText,
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );

    final resolvedHeroTag =
        heroTag ??
        (purchaseList.id != null
            ? 'purchase_list_card_${purchaseList.id}'
            : null);

    if (!enableHero || resolvedHeroTag == null) {
      return card;
    }

    return Hero(
      tag: resolvedHeroTag,
      child: Material(type: MaterialType.transparency, child: card),
    );
  }
}
