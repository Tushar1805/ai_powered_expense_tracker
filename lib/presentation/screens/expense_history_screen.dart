import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:expense_tracker/domain/entities/expense.dart';
import 'package:expense_tracker/presentation/widgets/empty_state.dart';
import 'package:expense_tracker/presentation/widgets/expense_tile.dart';

/// A complete, date-grouped record of expenses stored on the device.
class ExpenseHistoryScreen extends StatelessWidget {
  final List<Expense> expenses;
  final Future<void> Function(Expense expense) onEdit;
  final Future<bool> Function(Expense expense) onDelete;

  const ExpenseHistoryScreen({
    super.key,
    required this.expenses,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (expenses.isEmpty) {
      return const EmptyState(
        icon: Icons.history_outlined,
        title: 'No expense history yet',
        subtitle: 'Expenses you add will appear here, organized by month.',
      );
    }

    final expensesByMonth = <String, List<Expense>>{};
    for (final expense in expenses) {
      final month = DateFormat.yMMMM().format(expense.date);
      expensesByMonth.putIfAbsent(month, () => []).add(expense);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // Text('Expense history', style: Theme.of(context).textTheme.titleMedium),
        // const SizedBox(height: 4),
        Text(
          '${expenses.length} ${expenses.length == 1 ? 'expense' : 'expenses'} recorded',
          style:
              TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        for (final entry in expensesByMonth.entries) ...[
          Text(entry.key, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          ...entry.value.map(
            (expense) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ExpenseTile(
                expense: expense,
                onTap: () => onEdit(expense),
                onDelete: () => onDelete(expense),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
