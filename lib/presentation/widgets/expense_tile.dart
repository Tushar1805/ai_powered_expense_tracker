import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:expense_tracker/core/constants/app_categories.dart';
import 'package:expense_tracker/domain/entities/expense.dart';
import 'package:expense_tracker/core/theme/app_theme.dart';
import 'package:expense_tracker/presentation/widgets/category_chip.dart';

class ExpenseTile extends StatelessWidget {
  final Expense expense;
  final VoidCallback onTap;
  final Future<bool> Function() onDelete;

  const ExpenseTile(
      {super.key,
      required this.expense,
      required this.onTap,
      required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final color = categoryColor(expense.category);
    return Dismissible(
      key: ValueKey(expense.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
            color: Colors.red.shade400,
            borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (_) => onDelete(),
      child: Card(
        child: ListTile(
          onTap: onTap,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.15),
            child: Icon(categoryIcon(expense.category), color: color),
          ),
          title: Text(expense.merchant,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(
              '${expense.category.label} · ${DateFormat.yMMMd().format(expense.date)}'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('₹${expense.amount.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  if (expense.source.name == 'aiScan')
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.auto_awesome,
                          size: 14, color: AppTheme.aiAccent),
                    ),
                ],
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Delete expense',
                onPressed: () => onDelete(),
                icon: Icon(Icons.delete_outline,
                    color: Theme.of(context).colorScheme.error),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
