import 'package:expense_tracker/core/utils/result.dart';
import 'package:expense_tracker/domain/entities/expense.dart';

/// Contract the presentation layer (via BLoC) depends on. The concrete
/// implementation (SQLite-backed) lives in the data layer — this keeps
/// the storage choice swappable (e.g. Hive/Isar) without touching BLoCs.
abstract class ExpenseRepository {
  Future<Result<List<Expense>>> getAllExpenses();
  Future<Result<Expense>> addExpense(Expense expense);
  Future<Result<Expense>> updateExpense(Expense expense);
  Future<Result<void>> deleteExpense(String id);
}
