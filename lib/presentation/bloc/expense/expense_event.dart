part of 'expense_bloc.dart';

sealed class ExpenseEvent extends Equatable {
  const ExpenseEvent();
  @override
  List<Object?> get props => [];
}

class ExpensesLoadRequested extends ExpenseEvent {
  const ExpensesLoadRequested();
}

class ExpenseAdded extends ExpenseEvent {
  final Expense expense;
  const ExpenseAdded(this.expense);
  @override
  List<Object?> get props => [expense];
}

class ExpenseUpdated extends ExpenseEvent {
  final Expense expense;
  const ExpenseUpdated(this.expense);
  @override
  List<Object?> get props => [expense];
}

class ExpenseDeleted extends ExpenseEvent {
  final String id;
  const ExpenseDeleted(this.id);
  @override
  List<Object?> get props => [id];
}
