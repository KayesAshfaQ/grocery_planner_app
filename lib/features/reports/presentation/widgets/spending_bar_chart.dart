import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:grocery_planner_app/features/reports/domain/entities/spending_report.dart';
import 'package:intl/intl.dart';

/// Bar chart card visualizing daily (weekly period) or weekly (monthly period)
/// grocery spending using `fl_chart`.
class SpendingBarChart extends StatelessWidget {
  final SpendingReport report;
  final String currencySymbol;

  const SpendingBarChart({
    super.key,
    required this.report,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWeekly = report.period == ReportPeriod.weekly;
    final title = isWeekly ? 'Weekly Spending' : 'Monthly Spending';
    final subtitle = isWeekly ? 'Daily breakdown' : 'Weekly breakdown';

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.bar_chart_rounded,
                  color: theme.colorScheme.primary,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (!report.hasSpending)
              _buildEmptyState(theme)
            else
              _buildBarChart(context, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.55);
    return SizedBox(
      height: 180,
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bar_chart_rounded,
            size: 44,
            color: muted.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 10),
          Text(
            'No spending recorded for this period',
            style: theme.textTheme.titleSmall?.copyWith(
              color: muted,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Mark items with prices as purchased to see spending trends.',
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart(BuildContext context, ThemeData theme) {
    final points = report.timelinePoints;
    final maxAmount = points.fold<double>(
      0.0,
      (prev, point) => math.max(prev, point.amount),
    );
    final maxY = _computeNiceMaxY(maxAmount);
    final interval = maxY / 4;
    final currencyFormat = NumberFormat.currency(
      symbol: currencySymbol,
      decimalDigits: 2,
    );
    final barWidth = report.period == ReportPeriod.weekly ? 22.0 : 28.0;
    final mutedTextColor = theme.colorScheme.onSurface.withValues(alpha: 0.65);

    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY,
          minY: 0,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (group) => theme.colorScheme.inverseSurface,
              tooltipBorderRadius: BorderRadius.circular(8),
              tooltipPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                if (groupIndex < 0 || groupIndex >= points.length) return null;
                final point = points[groupIndex];
                return BarTooltipItem(
                  '${point.label}\n${currencyFormat.format(point.amount)}',
                  TextStyle(
                    color: theme.colorScheme.onInverseSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= points.length) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    space: 6,
                    child: Text(
                      points[index].label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: mutedTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 52,
                interval: interval,
                getTitlesWidget: (value, meta) {
                  if (value > maxY) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    space: 6,
                    child: Text(
                      _formatAxisValue(value),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: mutedTextColor,
                        fontSize: 10,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: interval,
            getDrawingHorizontalLine: (value) => FlLine(
              color: theme.dividerColor.withValues(alpha: 0.3),
              strokeWidth: 1,
              dashArray: [4, 4],
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List<BarChartGroupData>.generate(
            points.length,
            (index) {
              final point = points[index];
              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: point.amount,
                    width: barWidth,
                    color: theme.colorScheme.primary,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(6),
                    ),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: maxY,
                      color: theme.colorScheme.primary.withValues(alpha: 0.08),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  double _computeNiceMaxY(double maxAmount) {
    if (maxAmount <= 0) return 10.0;
    final padded = maxAmount * 1.2;
    final magnitude = math.pow(10, (math.log(padded) / math.ln10).floor());
    final step = (magnitude / 2).toDouble();
    if (step <= 0) return padded.ceilToDouble();
    final rounded = (padded / step).ceil() * step;
    return math.max(rounded, 4.0);
  }

  String _formatAxisValue(double value) {
    if (value == 0) return '${currencySymbol}0';
    if (value >= 1000000) {
      return '$currencySymbol${(value / 1000000).toStringAsFixed(1)}M';
    }
    if (value >= 1000) {
      return '$currencySymbol${(value / 1000).toStringAsFixed(1)}K';
    }
    if (value == value.roundToDouble()) {
      return '$currencySymbol${value.toInt()}';
    }
    return '$currencySymbol${value.toStringAsFixed(1)}';
  }
}
