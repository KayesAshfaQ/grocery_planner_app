import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/core/extensions/datetime_extension.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';
import 'package:grocery_planner_app/features/reports/domain/entities/spending_report.dart';
import 'package:grocery_planner_app/features/reports/presentation/blocs/reports_bloc.dart';
import 'package:grocery_planner_app/features/reports/presentation/widgets/category_breakdown_chart.dart';
import 'package:grocery_planner_app/features/reports/presentation/widgets/price_trend_chart_card.dart';
import 'package:grocery_planner_app/features/reports/presentation/widgets/spending_bar_chart.dart';
import 'package:grocery_planner_app/features/reports/presentation/widgets/spending_summary_cards.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/settings_action_button.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Reports & Analytics page displaying a collapsible floating [SliverAppBar],
/// pinned Date Range navigator, weekly/monthly spending charts, category
/// breakdown donut chart, and budget KPIs.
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
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<ReportsBloc, ReportsState>(
          builder: (context, state) {
            final scrollView = CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                const SliverAppBar(
                  title: Text('Reports & Analytics'),
                  floating: true,
                  snap: true,
                  pinned: false,
                  primary: false,
                  actions: [SettingsActionButton()],
                ),
                ..._buildBodySlivers(context, state, resolvedCurrency),
              ],
            );

            if (state is ReportsLoadedState) {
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
                      period: state.report.period,
                      referenceDate: bloc.currentReferenceDate,
                      isRefresh: true,
                    ),
                  );
                  await done;
                },
                child: scrollView,
              );
            }

            return scrollView;
          },
        ),
      ),
    );
  }

  List<Widget> _buildBodySlivers(
    BuildContext context,
    ReportsState state,
    String resolvedCurrency,
  ) {
    if (state is ReportsInitialState || state is ReportsLoadingState) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (state is ReportsErrorState) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _buildErrorState(context, state.message),
        ),
      ];
    }

    if (state is ReportsLoadedState) {
      final theme = Theme.of(context);
      final semantic = context.semanticColors;
      final report = state.report;
      final bloc = context.read<ReportsBloc>();

      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: SegmentedButton<ReportPeriod>(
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
                  bloc.add(ChangeReportPeriodEvent(selection.first));
                }
              },
            ),
          ),
        ),
        SliverPersistentHeader(
          pinned: true,
          delegate: _PinnedDateRangeHeaderDelegate(
            report: report,
            isRefreshing: state.isRefreshing,
            backgroundColor: theme.scaffoldBackgroundColor,
            borderColor: semantic.cardBorder,
            onPrevious: () => bloc.add(const NavigateReportDateEvent(-1)),
            onNext: () => bloc.add(const NavigateReportDateEvent(1)),
            onJumpToCurrent: () => bloc.add(
              LoadSpendingReportEvent(
                period: report.period,
                referenceDate: DateTime.now(),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          sliver: SliverList.list(
            children: [
              SpendingSummaryCards(
                report: report,
                currencySymbol: resolvedCurrency,
              ),
              AppGap.hLg,
              SpendingBarChart(
                report: report,
                currencySymbol: resolvedCurrency,
              ),
              AppGap.hLg,
              CategoryBreakdownChart(
                breakdown: report.categoryBreakdown,
                totalSpent: report.totalSpent,
                currencySymbol: resolvedCurrency,
              ),
              AppGap.hLg,
              PriceTrendChartCard(
                trackedItems: state.trackedCatalogItems,
                selectedTrend: state.selectedPriceTrend,
                isLoading: state.isLoadingPriceTrend,
                currencySymbol: resolvedCurrency,
                onSelectCatalogItem: (catalogId) {
                  bloc.add(SelectPriceTrendItemEvent(catalogId));
                },
              ),
              AppGap.hXl,
            ],
          ),
        ),
      ];
    }

    return const [SliverToBoxAdapter(child: SizedBox.shrink())];
  }

  Widget _buildErrorState(BuildContext context, String message) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: AppEdgeInsets.allXl,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 56,
              color: theme.colorScheme.error,
            ),
            AppGap.hLg,
            Text(
              'Unable to load spending report',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            AppGap.hSm,
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            AppGap.hLg,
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
}

class _PinnedDateRangeHeaderDelegate extends SliverPersistentHeaderDelegate {
  final SpendingReport report;
  final bool isRefreshing;
  final Color backgroundColor;
  final Color borderColor;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onJumpToCurrent;

  const _PinnedDateRangeHeaderDelegate({
    required this.report,
    required this.isRefreshing,
    required this.backgroundColor,
    required this.borderColor,
    required this.onPrevious,
    required this.onNext,
    required this.onJumpToCurrent,
  });

  static const double _headerHeight = 74.0;

  @override
  double get minExtent => _headerHeight;

  @override
  double get maxExtent => _headerHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        border: overlapsContent
            ? Border(bottom: BorderSide(color: borderColor))
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        child: Align(
          alignment: Alignment.center,
          child: _DateRangeCard(
            report: report,
            isRefreshing: isRefreshing,
            onPrevious: onPrevious,
            onNext: onNext,
            onJumpToCurrent: onJumpToCurrent,
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedDateRangeHeaderDelegate oldDelegate) {
    return report != oldDelegate.report ||
        isRefreshing != oldDelegate.isRefreshing ||
        backgroundColor != oldDelegate.backgroundColor ||
        borderColor != oldDelegate.borderColor;
  }
}

class _DateRangeCard extends StatelessWidget {
  final SpendingReport report;
  final bool isRefreshing;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onJumpToCurrent;

  const _DateRangeCard({
    required this.report,
    required this.isRefreshing,
    required this.onPrevious,
    required this.onNext,
    required this.onJumpToCurrent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCurrent = _isCurrentPeriod(report);

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: AppEdgeInsets.allXs,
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
                      padding: AppEdgeInsets.verticalXs,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _formatRangeLabel(report),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (!isCurrent)
                            Text(
                              'Tap to jump to current',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
          if (isRefreshing) const LinearProgressIndicator(minHeight: 2),
        ],
      ),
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
