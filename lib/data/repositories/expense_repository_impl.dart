import 'package:expense_tracker/core/utils/result.dart';
import 'package:expense_tracker/data/datasources/expense_local_datasource.dart';
import 'package:expense_tracker/data/models/expense_model.dart';
import 'package:expense_tracker/domain/entities/expense.dart';
import 'package:expense_tracker/domain/repositories/expense_repository.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final ExpenseLocalDataSource _localDataSource;
  ExpenseRepositoryImpl(this._localDataSource);

  @override
  Future<Result<List<Expense>>> getAllExpenses() async {
    try {
      final models = await _localDataSource.getAll();
      return Result.success(models);
    } catch (e) {
      return Result.failure(AppFailure.database('Could not load expenses: $e'));
    }
  }

  @override
  Future<Result<Expense>> addExpense(Expense expense) async {
    try {
      final model = ExpenseModel.fromEntity(expense);
      await _localDataSource.insert(model);
      return Result.success(model);
    } catch (e) {
      return Result.failure(AppFailure.database('Could not save expense: $e'));
    }
  }

  @override
  Future<Result<Expense>> updateExpense(Expense expense) async {
    try {
      final model = ExpenseModel.fromEntity(expense);
      await _localDataSource.update(model);
      return Result.success(model);
    } catch (e) {
      return Result.failure(AppFailure.database('Could not update expense: $e'));
    }
  }

  @override
  Future<Result<void>> deleteExpense(String id) async {
    try {
      await _localDataSource.delete(id);
      return const Result.success(null);
    } catch (e) {
      return Result.failure(AppFailure.database('Could not delete expense: $e'));
    }
  }
}
