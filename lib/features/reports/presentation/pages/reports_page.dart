import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/core/extensions/datetime_extension.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';
import 'package:grocery_planner_app/features/reports/domain/entities/spending_report.dart';
import 'package:grocery_planner_app/features/reports/presentation/blocs/reports_bloc.dart';
import 'package:grocery_planner_app/features/reports/presentation/widgets/category_breakdown_chart.dart';
import 'package:grocery_planner_app/features/reports/presentation/widgets/price_trend_chart_card.dart';
import 'package:grocery_planner_app/features/reports/presentation/widgets/spending_bar_chart.dart';
import 'package:grocery_planner_app/features/reports/presentation/widgets/spending_summary_cards.dart';
import 'package:intl/intl.dart';

/// Reports & Analytics page displaying weekly/monthly spending charts,
/// category breakdown donut chart, and budget KPIs.
class ReportsPage extends StatelessWidget {
  /// Optional currency override (primarily useful in widget tests).
  final String? currencySymbol;

  const ReportsPage({super.key, this.currencySymbol});

  /// Route path for this page.
  static const String routePath = '/reports';

  /// Factory method that wraps [ReportsPage] with its [ReportsBloc] provider.
  static Widget create() {
    return BlocProvider(
      create: (_) => sl<ReportsBloc>()..add(const LoadSpendingReportEvent()),
      child: const ReportsPage(),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (currencySymbol != null) {
      return _buildScaffold(context, currencySymbol!);
    }
    return ValueListenableBuilder<String>(
      valueListenable: UserSettingsService.instance.currencyNotifier,
      builder: (context, activeCurrency, _) =>
          _buildScaffold(context, activeCurrency),
    );
  }

  Widget _buildScaffold(BuildContext context, String resolvedCurrency) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: BlocBuilder<ReportsBloc, ReportsState>(
        builder: (context, state) {
          if (state is ReportsInitialState || state is ReportsLoadingState) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ReportsErrorState) {
            return _buildErrorState(context, state.message);
          }

          if (state is ReportsLoadedState) {
            return _buildLoadedBody(
              context: context,
              state: state,
              currencySymbol: resolvedCurrency,
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 56,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load spending report',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                final bloc = context.read<ReportsBloc>();
                bloc.add(
                  LoadSpendingReportEvent(
                    period: bloc.currentPeriod,
                    referenceDate: bloc.currentReferenceDate,
                  ),
                );
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadedBody({
    required BuildContext context,
    required ReportsLoadedState state,
    required String currencySymbol,
  }) {
    final report = state.report;
    final bloc = context.read<ReportsBloc>();

    return RefreshIndicator(
      onRefresh: () async {
        final done = bloc.stream.firstWhere(
          (next) =>
              (next is ReportsLoadedState && !next.isRefreshing) ||
              next is ReportsErrorState,
        );
        bloc.add(
          LoadSpendingReportEvent(
            period: report.period,
            referenceDate: bloc.currentReferenceDate,
            isRefresh: true,
          ),
        );
        await done;
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PeriodControlsHeader(
              report: report,
              isRefreshing: state.isRefreshing,
              onPeriodChanged: (period) =>
                  bloc.add(ChangeReportPeriodEvent(period)),
              onPrevious: () => bloc.add(const NavigateReportDateEvent(-1)),
              onNext: () => bloc.add(const NavigateReportDateEvent(1)),
              onJumpToCurrent: () => bloc.add(
                LoadSpendingReportEvent(
                  period: report.period,
                  referenceDate: DateTime.now(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SpendingSummaryCards(
              report: report,
              currencySymbol: currencySymbol,
            ),
            const SizedBox(height: 16),
            SpendingBarChart(
              report: report,
              currencySymbol: currencySymbol,
            ),
            const SizedBox(height: 16),
            CategoryBreakdownChart(
              breakdown: report.categoryBreakdown,
              totalSpent: report.totalSpent,
              currencySymbol: currencySymbol,
            ),
            const SizedBox(height: 16),
            PriceTrendChartCard(
              trackedItems: state.trackedCatalogItems,
              selectedTrend: state.selectedPriceTrend,
              isLoading: state.isLoadingPriceTrend,
              currencySymbol: currencySymbol,
              onSelectCatalogItem: (catalogId) {
                bloc.add(SelectPriceTrendItemEvent(catalogId));
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _PeriodControlsHeader extends StatelessWidget {
  final SpendingReport report;
  final bool isRefreshing;
  final ValueChanged<ReportPeriod> onPeriodChanged;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onJumpToCurrent;

  const _PeriodControlsHeader({
    required this.report,
    required this.isRefreshing,
    required this.onPeriodChanged,
    required this.onPrevious,
    required this.onNext,
    required this.onJumpToCurrent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCurrent = _isCurrentPeriod(report);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<ReportPeriod>(
          segments: const [
            ButtonSegment<ReportPeriod>(
              value: ReportPeriod.weekly,
              label: Text('Weekly'),
              icon: Icon(Icons.view_week_outlined),
            ),
            ButtonSegment<ReportPeriod>(
              value: ReportPeriod.monthly,
              label: Text('Monthly'),
              icon: Icon(Icons.calendar_month_outlined),
            ),
          ],
          selected: {report.period},
          onSelectionChanged: (selection) {
            if (selection.isNotEmpty) {
              onPeriodChanged(selection.first);
            }
          },
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      tooltip: report.period == ReportPeriod.weekly
                          ? 'Previous week'
                          : 'Previous month',
                      onPressed: onPrevious,
                    ),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: isCurrent ? null : onJumpToCurrent,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _formatRangeLabel(report),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              if (!isCurrent)
                                Text(
                                  'Tap to jump to current',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      tooltip: report.period == ReportPeriod.weekly
                          ? 'Next week'
                          : 'Next month',
                      onPressed: onNext,
                    ),
                  ],
                ),
              ),
              if (isRefreshing)
                const LinearProgressIndicator(minHeight: 2),
            ],
          ),
        ),
      ],
    );
  }

  bool _isCurrentPeriod(SpendingReport report) {
    final now = DateTime.now();
    if (report.period == ReportPeriod.weekly) {
      return report.rangeStart == now.startOfWeek;
    }
    return report.rangeStart == now.startOfMonth;
  }

  String _formatRangeLabel(SpendingReport report) {
    if (report.period == ReportPeriod.monthly) {
      return DateFormat('MMMM yyyy').format(report.rangeStart);
    }

    final start = report.rangeStart;
    final end = report.rangeEnd;
    if (start.year == end.year) {
      final startStr = DateFormat('MMM d').format(start);
      final endStr = DateFormat('MMM d, yyyy').format(end);
      return '$startStr \u2013 $endStr';
    }
    final startStr = DateFormat('MMM d, yyyy').format(start);
    final endStr = DateFormat('MMM d, yyyy').format(end);
    return '$startStr \u2013 $endStr';
  }
}
