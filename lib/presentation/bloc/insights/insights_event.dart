part of 'insights_bloc.dart';

sealed class InsightsEvent extends Equatable {
  const InsightsEvent();
  @override
  List<Object?> get props => [];
}

/// Fired when the user taps "Generate Report" — Feature B is explicitly
/// on-demand, not automatic, per the brief.
class InsightsGenerateRequested extends InsightsEvent {
  final List<Expense> expenses;
  const InsightsGenerateRequested(this.expenses);
  @override
  List<Object?> get props => [expenses];
}
