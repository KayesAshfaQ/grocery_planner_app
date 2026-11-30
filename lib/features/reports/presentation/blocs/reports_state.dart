part of 'reports_bloc.dart';

/// Base state class for [ReportsBloc].
abstract class ReportsState extends Equatable {
  const ReportsState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any report has been requested.
class ReportsInitialState extends ReportsState {
  const ReportsInitialState();
}

/// Full-screen loading state shown only on initial load (before any report exists).
class ReportsLoadingState extends ReportsState {
  const ReportsLoadingState();
}

/// State holding the currently loaded [SpendingReport] and optional [PriceTrendReport].
class ReportsLoadedState extends ReportsState {
  final SpendingReport report;
  final bool isRefreshing;
  final List<CatalogItem> trackedCatalogItems;
  final PriceTrendReport? selectedPriceTrend;
  final bool isLoadingPriceTrend;

  const ReportsLoadedState(
    this.report, {
    this.isRefreshing = false,
    this.trackedCatalogItems = const [],
    this.selectedPriceTrend,
    this.isLoadingPriceTrend = false,
  });

  ReportsLoadedState copyWith({
    SpendingReport? report,
    bool? isRefreshing,
    List<CatalogItem>? trackedCatalogItems,
    PriceTrendReport? selectedPriceTrend,
    bool clearSelectedPriceTrend = false,
    bool? isLoadingPriceTrend,
  }) {
    return ReportsLoadedState(
      report ?? this.report,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      trackedCatalogItems: trackedCatalogItems ?? this.trackedCatalogItems,
      selectedPriceTrend: clearSelectedPriceTrend
          ? null
          : (selectedPriceTrend ?? this.selectedPriceTrend),
      isLoadingPriceTrend: isLoadingPriceTrend ?? this.isLoadingPriceTrend,
    );
  }

  @override
  List<Object?> get props => [
        report,
        isRefreshing,
        trackedCatalogItems,
        selectedPriceTrend,
        isLoadingPriceTrend,
      ];
}

/// Error state emitted when report generation fails.
class ReportsErrorState extends ReportsState {
  final String message;

  const ReportsErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
