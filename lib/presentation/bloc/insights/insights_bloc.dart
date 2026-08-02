import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:expense_tracker/domain/entities/expense.dart';
import 'package:expense_tracker/domain/entities/spending_insight.dart';
import 'package:expense_tracker/domain/usecases/generate_insights_usecase.dart';

part 'insights_event.dart';
part 'insights_state.dart';

class InsightsBloc extends Bloc<InsightsEvent, InsightsState> {
  final GenerateInsightsUseCase _generateInsightsUseCase;

  InsightsBloc(this._generateInsightsUseCase) : super(const InsightsState()) {
    on<InsightsGenerateRequested>(_onGenerateRequested);
  }

  Future<void> _onGenerateRequested(
    InsightsGenerateRequested event,
    Emitter<InsightsState> emit,
  ) async {
    emit(state.copyWith(status: InsightsStatus.generating));
    final result = await _generateInsightsUseCase(event.expenses);
    result.when(
      success: (insight) => emit(state.copyWith(status: InsightsStatus.ready, insight: insight)),
      failure: (f) => emit(state.copyWith(status: InsightsStatus.error, errorMessage: f.message)),
    );
  }
}
