import 'package:material_ui/material_ui.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/core/extensions/datetime_extension.dart';
import 'package:grocery_planner_app/features/reports/domain/entities/spending_report.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_kpi_card.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_progress_bar.dart';
import 'package:intl/intl.dart';

/// Responsive 2x2 Tocly-style KPI summary cards for the active [SpendingReport].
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
    final semantic = context.semanticColors;
    final currencyFormat = NumberFormat.currency(
      symbol: currencySymbol,
      decimalDigits: 2,
    );

    final utilization = report.budgetUtilization;
    final budgetColor = _budgetStatusColor(utilization, semantic);
    final budgetBadge = report.hasBudget
        ? (utilization > 100
              ? 'Over'
              : utilization >= 75
              ? 'Near'
              : 'On track')
        : null;
    final budgetBadgeColors = _budgetBadgeColors(utilization, semantic);

    final now = DateTime.now();
    final isCurrentPeriod = report.period == ReportPeriod.weekly
        ? report.rangeStart == now.startOfWeek
        : report.rangeStart == now.startOfMonth;
    final periodSubtitle = report.period == ReportPeriod.weekly
        ? (isCurrentPeriod ? 'This week' : 'Selected week')
        : (isCurrentPeriod ? 'This month' : 'Selected month');

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: AppKpiCard(
                  icon: Icons.account_balance_wallet_outlined,
                  iconColor: theme.colorScheme.primary,
                  label: 'Total Spent',
                  value: currencyFormat.format(report.totalSpent),
                  subtitle: periodSubtitle,
                ),
              ),
              AppGap.wMd,
              Expanded(
                child: AppKpiCard(
                  icon: Icons.track_changes_outlined,
                  iconColor: budgetColor,
                  label: 'Budget Used',
                  value: report.hasBudget
                      ? '${utilization.toStringAsFixed(0)}%'
                      : 'No budget',
                  valueColor: report.hasBudget
                      ? budgetColor
                      : semantic.subtleText,
                  badgeText: budgetBadge,
                  badgeColor: budgetBadgeColors.$1,
                  badgeBackgroundColor: budgetBadgeColors.$2,
                  subtitle: report.hasBudget
                      ? 'of ${currencyFormat.format(report.totalBudget)}'
                      : 'Set a list budget',
                  footer: report.hasBudget
                      ? Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: AppProgressBar.compact(
                            value: utilization / 100.0,
                            color: budgetColor,
                            useTintedTrack: true,
                            semanticsLabel: 'Budget used',
                          ),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
        AppGap.hMd,
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: AppKpiCard(
                  icon: Icons.shopping_bag_outlined,
                  iconColor: theme.colorScheme.secondary,
                  label: 'Purchased Items',
                  value: '${report.purchasedItemCount}',
                  subtitle: report.purchasedItemCount == 1
                      ? 'item bought'
                      : 'items bought',
                ),
              ),
              AppGap.wMd,
              Expanded(
                child: AppKpiCard(
                  icon: Icons.check_circle_outline,
                  iconColor: theme.colorScheme.tertiary,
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

  Color _budgetStatusColor(double utilization, AppSemanticColors semantic) {
    if (!report.hasBudget) {
      return semantic.subtleText;
    }
    if (utilization > 100.0) {
      return semantic.overBudget;
    }
    if (utilization >= 75.0) {
      return semantic.warning;
    }
    return semantic.info;
  }

  (Color, Color) _budgetBadgeColors(
    double utilization,
    AppSemanticColors semantic,
  ) {
    if (utilization > 100.0) {
      return (semantic.onOverBudgetContainer, semantic.overBudgetContainer);
    }
    if (utilization >= 75.0) {
      return (semantic.onWarningContainer, semantic.warningContainer);
    }
    return (semantic.onInfoContainer, semantic.infoContainer);
  }
}
