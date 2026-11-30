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

/// State holding the currently loaded [SpendingReport].
class ReportsLoadedState extends ReportsState {
  final SpendingReport report;
  final bool isRefreshing;

  const ReportsLoadedState(
    this.report, {
    this.isRefreshing = false,
  });

  ReportsLoadedState copyWith({
    SpendingReport? report,
    bool? isRefreshing,
  }) {
    return ReportsLoadedState(
      report ?? this.report,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [report, isRefreshing];
}

/// Error state emitted when report generation fails.
class ReportsErrorState extends ReportsState {
  final String message;

  const ReportsErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
