import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/data/models/expense_model.dart';

/// Talks directly to sqflite. No business logic here — it just moves
/// rows in and out. The repository above it is the seam where domain
/// rules (if any) would sit.
class ExpenseLocalDataSource {
  final AppDatabase _appDatabase;
  ExpenseLocalDataSource(this._appDatabase);

  Future<List<ExpenseModel>> getAll() async {
    final db = await _appDatabase.database;
    final rows = await db.query(AppDatabase.tableExpenses, orderBy: 'date DESC, createdAt DESC');
    return rows.map(ExpenseModel.fromMap).toList();
  }

  Future<void> insert(ExpenseModel expense) async {
    final db = await _appDatabase.database;
    await db.insert(AppDatabase.tableExpenses, expense.toMap());
  }

  Future<void> update(ExpenseModel expense) async {
    final db = await _appDatabase.database;
    await db.update(
      AppDatabase.tableExpenses,
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<void> delete(String id) async {
    final db = await _appDatabase.database;
    await db.delete(AppDatabase.tableExpenses, where: 'id = ?', whereArgs: [id]);
  }
}
