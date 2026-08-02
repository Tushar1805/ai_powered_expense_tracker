import 'package:equatable/equatable.dart';
import 'package:expense_tracker/core/constants/app_categories.dart';

enum ExpenseSource { manual, aiScan }

/// Pure domain entity — no SQLite, no JSON here. Framework-specific
/// serialization lives on ExpenseModel in the data layer so the domain
/// layer stays testable and storage-agnostic.
class Expense extends Equatable {
  final String id;
  final String merchant;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String? note;
  final ExpenseSource source;
  final DateTime createdAt;

  const Expense({
    required this.id,
    required this.merchant,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
    this.source = ExpenseSource.manual,
    required this.createdAt,
  });

  Expense copyWith({
    String? merchant,
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
    String? note,
    ExpenseSource? source,
  }) {
    return Expense(
      id: id,
      merchant: merchant ?? this.merchant,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
      source: source ?? this.source,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [id, merchant, amount, category, date, note, source, createdAt];
}
