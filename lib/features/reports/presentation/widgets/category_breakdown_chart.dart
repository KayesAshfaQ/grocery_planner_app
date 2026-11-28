import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:grocery_planner_app/features/reports/domain/entities/spending_report.dart';
import 'package:intl/intl.dart';

/// Interactive donut chart and sorted legend showing spending by category.
class CategoryBreakdownChart extends StatefulWidget {
  final List<CategorySpending> breakdown;
  final double totalSpent;
  final String currencySymbol;

  const CategoryBreakdownChart({
    super.key,
    required this.breakdown,
    required this.totalSpent,
    required this.currencySymbol,
  });

  @override
  State<CategoryBreakdownChart> createState() => _CategoryBreakdownChartState();
}

class _CategoryBreakdownChartState extends State<CategoryBreakdownChart> {
  static const List<Color> _palette = [
    Color(0xFF4CAF50), // Green
    Color(0xFF2196F3), // Blue
    Color(0xFFFF9800), // Orange
    Color(0xFF9C27B0), // Purple
    Color(0xFF009688), // Teal
    Color(0xFFE91E63), // Pink
    Color(0xFF3F51B5), // Indigo
    Color(0xFFFF5722), // Deep Orange
    Color(0xFF00BCD4), // Cyan
    Color(0xFF795548), // Brown
    Color(0xFF607D8B), // Blue Grey
    Color(0xFF8BC34A), // Light Green
  ];

  static const Color _uncategorizedColor = Color(0xFF9E9E9E);

  int _touchedIndex = -1;

  @override
  void didUpdateWidget(covariant CategoryBreakdownChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_touchedIndex >= widget.breakdown.length) {
      _touchedIndex = -1;
    }
  }

  Color _colorForCategory(CategorySpending category, int index) {
    if (category.categoryId == null &&
        category.categoryName == 'Uncategorized') {
      return _uncategorizedColor;
    }
    return _palette[index % _palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
                        'Spending by Category',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.breakdown.isEmpty
                            ? 'Category distribution'
                            : '${widget.breakdown.length} ${widget.breakdown.length == 1 ? 'category' : 'categories'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.pie_chart_outline_rounded,
                  color: theme.colorScheme.primary,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (widget.breakdown.isEmpty || widget.totalSpent <= 0)
              _buildEmptyState(theme)
            else ...[
              _buildDonutChart(theme),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 8),
              _buildLegend(theme),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.55);
    return SizedBox(
      height: 160,
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.pie_chart_outline_rounded,
            size: 44,
            color: muted.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 10),
          Text(
            'No category breakdown yet',
            style: theme.textTheme.titleSmall?.copyWith(
              color: muted,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Purchased items will appear grouped by category here.',
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDonutChart(ThemeData theme) {
    final currencyFormat = NumberFormat.currency(
      symbol: widget.currencySymbol,
      decimalDigits: 2,
    );
    final selected =
        (_touchedIndex >= 0 && _touchedIndex < widget.breakdown.length)
            ? widget.breakdown[_touchedIndex]
            : null;

    return SizedBox(
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (FlTouchEvent event, pieTouchResponse) {
                  if (!event.isInterestedForInteractions ||
                      pieTouchResponse == null ||
                      pieTouchResponse.touchedSection == null) {
                    return;
                  }
                  final index =
                      pieTouchResponse.touchedSection!.touchedSectionIndex;
                  setState(() {
                    if (event is FlTapUpEvent) {
                      _touchedIndex = (_touchedIndex == index) ? -1 : index;
                    } else if (index >= 0) {
                      _touchedIndex = index;
                    }
                  });
                },
              ),
              borderData: FlBorderData(show: false),
              sectionsSpace: 2,
              centerSpaceRadius: 58,
              sections: List<PieChartSectionData>.generate(
                widget.breakdown.length,
                (index) {
                  final item = widget.breakdown[index];
                  final isTouched = index == _touchedIndex;
                  final color = _colorForCategory(item, index);
                  final showTitle = item.percentage >= 8.0 || isTouched;

                  return PieChartSectionData(
                    color: color,
                    value: item.amount,
                    title: showTitle
                        ? '${item.percentage.toStringAsFixed(0)}%'
                        : '',
                    radius: isTouched ? 52 : 44,
                    titleStyle: TextStyle(
                      fontSize: isTouched ? 13 : 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: const [
                        Shadow(color: Colors.black38, blurRadius: 2),
                      ],
                    ),
                  );
                },
              ),
            ),
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
          ),
          SizedBox(
            width: 104,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  selected?.categoryName ?? 'Total',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    currencyFormat.format(
                      selected?.amount ?? widget.totalSpent,
                    ),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (selected != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${selected.percentage.toStringAsFixed(1)}%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend(ThemeData theme) {
    final currencyFormat = NumberFormat.currency(
      symbol: widget.currencySymbol,
      decimalDigits: 2,
    );
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return Column(
      children: List<Widget>.generate(widget.breakdown.length, (index) {
        final item = widget.breakdown[index];
        final color = _colorForCategory(item, index);
        final isSelected = index == _touchedIndex;

        return InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            setState(() {
              _touchedIndex = isSelected ? -1 : index;
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? color.withValues(alpha: 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.categoryName,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${item.itemCount} ${item.itemCount == 1 ? 'item' : 'items'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      currencyFormat.format(item.amount),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${item.percentage.toStringAsFixed(1)}%',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
