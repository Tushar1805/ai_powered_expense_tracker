import 'package:expense_tracker/core/constants/app_categories.dart';
import 'package:expense_tracker/domain/entities/expense.dart';

/// Data-layer model. Extends the domain entity and adds (de)serialization
/// so `sqflite` — which only speaks `Map<String, Object?>` — never leaks
/// into the domain or presentation layers.
class ExpenseModel extends Expense {
  const ExpenseModel({
    required super.id,
    required super.merchant,
    required super.amount,
    required super.category,
    required super.date,
    super.note,
    super.source,
    required super.createdAt,
  });

  factory ExpenseModel.fromEntity(Expense e) => ExpenseModel(
        id: e.id,
        merchant: e.merchant,
        amount: e.amount,
        category: e.category,
        date: e.date,
        note: e.note,
        source: e.source,
        createdAt: e.createdAt,
      );

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'merchant': merchant,
      'amount': amount,
      'category': category.name,
      'date': date.toIso8601String(),
      'note': note,
      'source': source.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ExpenseModel.fromMap(Map<String, Object?> map) {
    return ExpenseModel(
      id: map['id'] as String,
      merchant: map['merchant'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: ExpenseCategory.fromStorageValue(map['category'] as String),
      date: DateTime.parse(map['date'] as String),
      note: map['note'] as String?,
      source: ExpenseSource.values.firstWhere(
        (s) => s.name == map['source'],
        orElse: () => ExpenseSource.manual,
      ),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
