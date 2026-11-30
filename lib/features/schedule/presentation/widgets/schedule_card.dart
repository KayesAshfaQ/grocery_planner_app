import 'package:flutter/material.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/core/extensions/datetime_extension.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_schedule.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/schedule_recurrence.dart';

/// Material 3 card displaying a scheduled shopping trip summary, countdown badge,
/// and optional recurrence cadence indicator.
class ScheduleCard extends StatelessWidget {
  final PurchaseSchedule schedule;
  final VoidCallback? onTap;

  const ScheduleCard({
    super.key,
    required this.schedule,
    this.onTap,
  });

  String get _listTitle {
    final name = schedule.purchaseList?.name?.trim();
    if (name != null && name.isNotEmpty) {
      return name;
    }
    return 'Shopping List #${schedule.listId}';
  }

  bool get _isOverdue =>
      !schedule.isCompleted && schedule.marketDate.isBefore(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semanticColors;

    final statusBadge = _buildStatusBadge(context);
    final address = schedule.storeAddress?.trim();
    final note = schedule.note?.trim();
    final purchaseList = schedule.purchaseList;
    final isRecurring = schedule.recurrence != ScheduleRecurrence.none;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
                      color: schedule.isCompleted
                          ? semantic.successContainer
                          : _isOverdue
                              ? semantic.overBudgetContainer
                              : colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      schedule.isCompleted
                          ? Icons.check_circle_outline
                          : Icons.shopping_bag_outlined,
                      color: schedule.isCompleted
                          ? semantic.success
                          : _isOverdue
                              ? semantic.overBudget
                              : colorScheme.onPrimaryContainer,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _listTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            decoration: schedule.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 14,
                              color: _isOverdue
                                  ? semantic.overBudget
                                  : semantic.subtleText,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                schedule.marketDate.displayDateTime,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: _isOverdue
                                      ? semantic.overBudget
                                      : semantic.subtleText,
                                  fontWeight: _isOverdue
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  statusBadge,
                ],
              ),
              if ((address != null && address.isNotEmpty) ||
                  schedule.notifyAt != null ||
                  isRecurring) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (isRecurring)
                      _InfoChip(
                        icon: Icons.repeat_rounded,
                        label: schedule.recurrence.label,
                        backgroundColor: colorScheme.primaryContainer,
                        foregroundColor: colorScheme.onPrimaryContainer,
                      ),
                    if (address != null && address.isNotEmpty)
                      _InfoChip(
                        icon: Icons.location_on_outlined,
                        label: address,
                        backgroundColor: semantic.mutedSurface,
                        foregroundColor: semantic.subtleText,
                      ),
                    if (schedule.notifyAt != null)
                      _InfoChip(
                        icon: schedule.isCompleted
                            ? Icons.notifications_off_outlined
                            : Icons.notifications_active_outlined,
                        label: _formatReminderLabel(schedule.notifyAt!),
                        backgroundColor: schedule.isCompleted
                            ? semantic.mutedSurface
                            : colorScheme.secondaryContainer,
                        foregroundColor: schedule.isCompleted
                            ? semantic.subtleText
                            : colorScheme.onSecondaryContainer,
                      ),
                  ],
                ),
              ],
              if (purchaseList != null) ...[
                const SizedBox(height: 12),
                _ItemProgressSection(
                  totalCount: purchaseList.purchaseItems.length,
                  purchasedCount: purchaseList.purchaseItems
                      .where((item) => item.isPurchased)
                      .length,
                  isCompleted: schedule.isCompleted,
                ),
              ],
              if (note != null && note.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.notes_outlined,
                      size: 16,
                      color: semantic.subtleText,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        note,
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
  }

  String _countdownLabel() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(
      schedule.marketDate.year,
      schedule.marketDate.month,
      schedule.marketDate.day,
    );
    final diffDays = target.difference(today).inDays;
    if (diffDays == 0) return 'Today';
    if (diffDays == 1) return 'Tomorrow';
    if (diffDays > 1) return 'In $diffDays days';
    return 'Upcoming';
  }

  Widget _buildStatusBadge(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;

    late final String label;
    late final Color backgroundColor;
    late final Color textColor;

    if (schedule.isCompleted) {
      label = 'Completed';
      backgroundColor = semantic.successContainer;
      textColor = semantic.success;
    } else if (_isOverdue) {
      label = 'Overdue';
      backgroundColor = semantic.overBudgetContainer;
      textColor = semantic.overBudget;
    } else if (schedule.marketDate.isToday) {
      label = 'Today';
      backgroundColor = semantic.warningContainer;
      textColor = semantic.warning;
    } else {
      label = _countdownLabel();
      backgroundColor = colorScheme.primaryContainer;
      textColor = colorScheme.onPrimaryContainer;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }

  String _formatReminderLabel(DateTime notifyAt) {
    final sameDay = notifyAt.year == schedule.marketDate.year &&
        notifyAt.month == schedule.marketDate.month &&
        notifyAt.day == schedule.marketDate.day;
    if (sameDay) {
      return 'Reminder ${notifyAt.timeFormat}';
    }
    return 'Reminder ${notifyAt.displayDateTime}';
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 260),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foregroundColor),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: foregroundColor,
                    fontWeight: FontWeight.w500,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemProgressSection extends StatelessWidget {
  final int totalCount;
  final int purchasedCount;
  final bool isCompleted;

  const _ItemProgressSection({
    required this.totalCount,
    required this.purchasedCount,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semanticColors;

    if (totalCount == 0) {
      return Text(
        'No items in linked list yet',
        style: theme.textTheme.bodySmall?.copyWith(
          color: semantic.subtleText,
        ),
      );
    }

    final progress = purchasedCount / totalCount;
    final itemWord = totalCount == 1 ? 'item' : 'items';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'List Progress',
              style: theme.textTheme.labelSmall?.copyWith(
                color: semantic.subtleText,
              ),
            ),
            Text(
              '$purchasedCount / $totalCount $itemWord',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: isCompleted ? semantic.success : colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: semantic.mutedSurface,
            valueColor: AlwaysStoppedAnimation<Color>(
              isCompleted ? semantic.success : colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}
