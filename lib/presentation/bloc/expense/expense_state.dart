part of 'expense_bloc.dart';

enum ExpenseStatus { initial, loading, loaded, error }

class ExpenseState extends Equatable {
  final ExpenseStatus status;
  final List<Expense> expenses;
  final String? errorMessage;

  /// Transient flag so the UI can show a one-off snackbar on
  /// add/update/delete without re-triggering on every rebuild.
  final String? lastActionMessage;

  const ExpenseState({
    this.status = ExpenseStatus.initial,
    this.expenses = const [],
    this.errorMessage,
    this.lastActionMessage,
  });

  double get total => expenses.fold(0, (sum, e) => sum + e.amount);

  ExpenseState copyWith({
    ExpenseStatus? status,
    List<Expense>? expenses,
    String? errorMessage,
    String? lastActionMessage,
  }) {
    return ExpenseState(
      status: status ?? this.status,
      expenses: expenses ?? this.expenses,
      errorMessage: errorMessage,
      lastActionMessage: lastActionMessage,
    );
  }

  @override
  List<Object?> get props => [status, expenses, errorMessage, lastActionMessage];
}
