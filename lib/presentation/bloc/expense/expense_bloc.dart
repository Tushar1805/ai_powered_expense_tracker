import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:expense_tracker/domain/entities/expense.dart';
import 'package:expense_tracker/domain/repositories/expense_repository.dart';

part 'expense_event.dart';
part 'expense_state.dart';

/// The "ViewModel" in this MVVM setup: owns all expense-list state,
/// talks only to the [ExpenseRepository] (never to sqflite directly),
/// and exposes an immutable [ExpenseState] the View reacts to.
class ExpenseBloc extends Bloc<ExpenseEvent, ExpenseState> {
  final ExpenseRepository _repository;

  ExpenseBloc(this._repository) : super(const ExpenseState()) {
    on<ExpensesLoadRequested>(_onLoadRequested);
    on<ExpenseAdded>(_onAdded);
    on<ExpenseUpdated>(_onUpdated);
    on<ExpenseDeleted>(_onDeleted);
  }

  Future<void> _onLoadRequested(
      ExpensesLoadRequested event, Emitter<ExpenseState> emit) async {
    emit(state.copyWith(status: ExpenseStatus.loading));
    final result = await _repository.getAllExpenses();
    result.when(
      success: (expenses) => emit(
          state.copyWith(status: ExpenseStatus.loaded, expenses: expenses)),
      failure: (f) => emit(
          state.copyWith(status: ExpenseStatus.error, errorMessage: f.message)),
    );
  }

  Future<void> _onAdded(ExpenseAdded event, Emitter<ExpenseState> emit) async {
    final result = await _repository.addExpense(event.expense);
    await result.when(
      success: (_) async {
        final refreshed = await _repository.getAllExpenses();

        refreshed.when(
          success: (expenses) {
            emit(state.copyWith(
              status: ExpenseStatus.loaded,
              expenses: expenses,
              lastActionMessage: 'Expense added',
            ));
          },
          failure: (f) {
            emit(state.copyWith(
              status: ExpenseStatus.error,
              errorMessage: f.message,
            ));
          },
        );
      },
      failure: (f) async {
        emit(state.copyWith(
          status: ExpenseStatus.error,
          errorMessage: f.message,
        ));
      },
    );
  }

  Future<void> _onUpdated(
      ExpenseUpdated event, Emitter<ExpenseState> emit) async {
    final result = await _repository.updateExpense(event.expense);
    result.when(
      success: (updated) {
        final newList = [
          for (final e in state.expenses)
            if (e.id == updated.id) updated else e,
        ];
        emit(state.copyWith(
            expenses: newList, lastActionMessage: 'Expense updated'));
      },
      failure: (f) => emit(
          state.copyWith(status: ExpenseStatus.error, errorMessage: f.message)),
    );
  }

  Future<void> _onDeleted(
      ExpenseDeleted event, Emitter<ExpenseState> emit) async {
    final result = await _repository.deleteExpense(event.id);
    result.when(
      success: (_) {
        final newList = state.expenses.where((e) => e.id != event.id).toList();
        emit(state.copyWith(
            expenses: newList, lastActionMessage: 'Expense deleted'));
      },
      failure: (f) => emit(
          state.copyWith(status: ExpenseStatus.error, errorMessage: f.message)),
    );
  }
}
