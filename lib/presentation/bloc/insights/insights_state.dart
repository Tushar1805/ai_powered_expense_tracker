part of 'insights_bloc.dart';

enum InsightsStatus { initial, generating, ready, error }

class InsightsState extends Equatable {
  final InsightsStatus status;
  final SpendingInsight? insight;
  final String? errorMessage;

  const InsightsState({
    this.status = InsightsStatus.initial,
    this.insight,
    this.errorMessage,
  });

  InsightsState copyWith({
    InsightsStatus? status,
    SpendingInsight? insight,
    String? errorMessage,
  }) {
    return InsightsState(
      status: status ?? this.status,
      insight: insight ?? this.insight,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, insight, errorMessage];
}
