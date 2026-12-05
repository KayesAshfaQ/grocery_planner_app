import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/features/reports/domain/entities/price_trend_report.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_section_header.dart';
import 'package:intl/intl.dart';

/// Interactive price fluctuation [LineChart] card for tracked catalog items.
class PriceTrendChartCard extends StatelessWidget {
  final List<CatalogItem> trackedItems;
  final PriceTrendReport? selectedTrend;
  final bool isLoading;
  final String currencySymbol;
  final ValueChanged<int> onSelectCatalogItem;

  const PriceTrendChartCard({
    super.key,
    required this.trackedItems,
    required this.selectedTrend,
    required this.isLoading,
    required this.currencySymbol,
    required this.onSelectCatalogItem,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final currencyFormat = NumberFormat.currency(
      symbol: currencySymbol,
      decimalDigits: 2,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppSectionHeader(
              title: 'Price Trends',
              subtitle: 'Historical unit price fluctuations',
              leadingIcon: Icons.show_chart_rounded,
            ),
            const SizedBox(height: 12),
            if (trackedItems.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.price_change_outlined,
                        size: 40,
                        color: semantic.subtleText.withValues(alpha: 0.7),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No price history recorded yet',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Add unit prices to catalog items in your shopping lists to track price changes over time.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: semantic.subtleText,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              DropdownButtonFormField<int>(
                key: ValueKey(selectedTrend?.catalogItem.id),
                initialValue:
                    selectedTrend?.catalogItem.id ?? trackedItems.first.id,
                decoration: const InputDecoration(
                  labelText: 'Select Catalog Item',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                items: trackedItems
                    .where((item) => item.id != null)
                    .map(
                      (item) => DropdownMenuItem<int>(
                        value: item.id!,
                        child: Text(
                          item.defaultUnit?.isNotEmpty == true
                              ? '${item.name} (${item.defaultUnit})'
                              : item.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (catalogId) {
                  if (catalogId != null) {
                    onSelectCatalogItem(catalogId);
                  }
                },
              ),
              const SizedBox(height: 14),
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (selectedTrend != null && selectedTrend!.hasData) ...[
                _StatPillsRow(
                  trend: selectedTrend!,
                  currencyFormat: currencyFormat,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 200,
                  child: _buildLineChart(
                    context,
                    selectedTrend!,
                    currencyFormat,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLineChart(
    BuildContext context,
    PriceTrendReport trend,
    NumberFormat currencyFormat,
  ) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final points = trend.points;

    final spots = List<FlSpot>.generate(
      points.length,
      (i) => FlSpot(i.toDouble(), points[i].price),
    );

    final minY = (trend.minPrice * 0.9).floorToDouble();
    final maxY = trend.maxPrice == trend.minPrice
        ? (trend.maxPrice + 10).ceilToDouble()
        : (trend.maxPrice * 1.1).ceilToDouble();

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: points.length > 1 ? (points.length - 1).toDouble() : 1,
        minY: minY < 0 ? 0 : minY,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: semantic.cardBorder,
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 48,
              getTitlesWidget: (value, meta) {
                return Text(
                  '$currencySymbol${value.toStringAsFixed(0)}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: semantic.subtleText,
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: points.length <= 4
                  ? 1
                  : (points.length / 4).ceilToDouble(),
              getTitlesWidget: (value, meta) {
                final index = value.round();
                if (index < 0 || index >= points.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    DateFormat('MMM d').format(points[index].recordedAt),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: semantic.subtleText,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final idx = spot.x.round().clamp(0, points.length - 1);
                final point = points[idx];
                return LineTooltipItem(
                  '${DateFormat('MMM d, yyyy').format(point.recordedAt)}\n'
                  '${currencyFormat.format(point.price)}',
                  TextStyle(
                    color: theme.colorScheme.onInverseSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: points.length > 2,
            color: theme.colorScheme.secondary,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                radius: 4,
                color: theme.colorScheme.secondary,
                strokeWidth: 2,
                strokeColor: theme.colorScheme.surfaceContainerLowest,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  theme.colorScheme.secondary.withValues(alpha: 0.24),
                  theme.colorScheme.secondary.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPillsRow extends StatelessWidget {
  final PriceTrendReport trend;
  final NumberFormat currencyFormat;

  const _StatPillsRow({required this.trend, required this.currencyFormat});

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final deltaPct = trend.deltaPercentage;
    String deltaText = '—';
    Color deltaColor = semantic.subtleText;
    if (deltaPct != null) {
      final sign = deltaPct > 0 ? '+' : '';
      deltaText = '$sign${deltaPct.toStringAsFixed(1)}%';
      deltaColor = deltaPct > 0
          ? semantic.overBudget
          : deltaPct < 0
          ? semantic.success
          : semantic.subtleText;
    }

    return Row(
      children: [
        Expanded(
          child: _MiniStat(
            label: 'Min',
            value: currencyFormat.format(trend.minPrice),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MiniStat(
            label: 'Avg',
            value: currencyFormat.format(trend.averagePrice),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MiniStat(
            label: 'Max',
            value: currencyFormat.format(trend.maxPrice),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MiniStat(
            label: 'Change',
            value: deltaText,
            valueColor: deltaColor,
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _MiniStat({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: semantic.mutedSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: semantic.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: semantic.subtleText,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: valueColor ?? theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
