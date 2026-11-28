import 'package:flutter/material.dart';
import 'package:grocery_planner_app/features/reports/domain/entities/spending_report.dart';
import 'package:intl/intl.dart';

/// Responsive 2x2 KPI summary cards for the active [SpendingReport].
class SpendingSummaryCards extends StatelessWidget {
  final SpendingReport report;
  final String currencySymbol;

  const SpendingSummaryCards({
    super.key,
    required this.report,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(
      symbol: currencySymbol,
      decimalDigits: 2,
    );

    final utilization = report.budgetUtilization;
    final budgetColor = _budgetStatusColor(utilization, theme);

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _KpiCard(
                  icon: Icons.account_balance_wallet_outlined,
                  iconColor: theme.colorScheme.primary,
                  label: 'Total Spent',
                  value: currencyFormat.format(report.totalSpent),
                  subtitle: report.period == ReportPeriod.weekly
                      ? 'This week'
                      : 'This month',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiCard(
                  icon: Icons.track_changes_outlined,
                  iconColor: budgetColor,
                  label: 'Budget Used',
                  value: report.hasBudget
                      ? '${utilization.toStringAsFixed(0)}%'
                      : 'No budget',
                  valueColor: report.hasBudget
                      ? budgetColor
                      : theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  subtitle: report.hasBudget
                      ? 'of ${currencyFormat.format(report.totalBudget)}'
                      : 'Set a list budget',
                  footer: report.hasBudget
                      ? Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: (utilization / 100.0).clamp(0.0, 1.0),
                              minHeight: 6,
                              backgroundColor:
                                  budgetColor.withValues(alpha: 0.16),
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(budgetColor),
                            ),
                          ),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _KpiCard(
                  icon: Icons.shopping_bag_outlined,
                  iconColor: Colors.teal.shade600,
                  label: 'Purchased Items',
                  value: '${report.purchasedItemCount}',
                  subtitle: report.purchasedItemCount == 1
                      ? 'item bought'
                      : 'items bought',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiCard(
                  icon: Icons.check_circle_outline,
                  iconColor: Colors.indigo.shade500,
                  label: 'Completed Lists',
                  value: '${report.completedListCount}',
                  subtitle: report.completedListCount == 1
                      ? 'list finished'
                      : 'lists finished',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _budgetStatusColor(double utilization, ThemeData theme) {
    if (!report.hasBudget) {
      return theme.colorScheme.onSurface.withValues(alpha: 0.5);
    }
    if (utilization > 100.0) {
      return Colors.red.shade600;
    }
    if (utilization >= 75.0) {
      return Colors.orange.shade700;
    }
    return Colors.green.shade600;
  }
}

class _KpiCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color? valueColor;
  final String subtitle;
  final Widget? footer;

  const _KpiCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.valueColor,
    required this.subtitle,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedColor = theme.colorScheme.onSurface.withValues(alpha: 0.65);

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 18, color: iconColor),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: mutedColor,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: valueColor ?? theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(color: mutedColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (footer != null) footer!,
          ],
        ),
      ),
    );
  }
}
