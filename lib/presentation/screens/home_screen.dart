import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:expense_tracker/core/di/injector.dart';
import 'package:expense_tracker/core/theme/app_theme.dart';
import 'package:expense_tracker/domain/entities/expense.dart';
import 'package:expense_tracker/presentation/bloc/expense/expense_bloc.dart';
import 'package:expense_tracker/presentation/screens/add_edit_expense_screen.dart';
import 'package:expense_tracker/presentation/screens/expense_history_screen.dart';
import 'package:expense_tracker/presentation/screens/insights_screen.dart';
import 'package:expense_tracker/presentation/screens/receipt_scan_screen.dart';
import 'package:expense_tracker/presentation/widgets/empty_state.dart';
import 'package:expense_tracker/presentation/widgets/expense_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ExpenseBloc>()..add(const ExpensesLoadRequested()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();
  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_appBarTitle)),
      body: BlocConsumer<ExpenseBloc, ExpenseState>(
        listenWhen: (p, c) =>
            p.lastActionMessage != c.lastActionMessage &&
            c.lastActionMessage != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(state.lastActionMessage!),
                duration: const Duration(seconds: 1)),
          );
        },
        builder: (context, state) {
          return IndexedStack(
            index: _tab,
            children: [
              _ExpensesTab(
                state: state,
                onEdit: (expense) => _editExpense(context, expense),
                onDelete: (expense) => _confirmDelete(context, expense),
              ),
              InsightsScreen(expenses: state.expenses),
              ExpenseHistoryScreen(
                expenses: state.expenses,
                onEdit: (expense) => _editExpense(context, expense),
                onDelete: (expense) => _confirmDelete(context, expense),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Expenses'),
          NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights),
              label: 'Insights'),
          NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history),
              label: 'History'),
        ],
      ),
      floatingActionButton: _tab == 0
          ? _AddExpenseFab(
              onAdded: (e) => context.read<ExpenseBloc>().add(ExpenseAdded(e)))
          : null,
    );
  }

  String get _appBarTitle {
    switch (_tab) {
      case 0:
        return 'Expense Tracker';
      case 1:
        return 'AI Insights';
      case 2:
        return 'Expense History';
      default:
        return 'Expense Tracker';
    }
  }

  Future<void> _editExpense(BuildContext context, Expense expense) async {
    final updated = await Navigator.of(context).push<Expense>(
      MaterialPageRoute(
          builder: (_) => AddEditExpenseScreen(existing: expense)),
    );
    if (updated != null && context.mounted) {
      context.read<ExpenseBloc>().add(ExpenseUpdated(updated));
    }
  }

  Future<bool> _confirmDelete(BuildContext context, Expense expense) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete expense?'),
        content: Text('Remove ${expense.merchant} from your expense history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true && context.mounted) {
      context.read<ExpenseBloc>().add(ExpenseDeleted(expense.id));
      return true;
    }
    return false;
  }
}

class _ExpensesTab extends StatelessWidget {
  final ExpenseState state;
  final Future<void> Function(Expense expense) onEdit;
  final Future<bool> Function(Expense expense) onDelete;

  const _ExpensesTab({
    required this.state,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (state.status == ExpenseStatus.loading && state.expenses.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.expenses.isEmpty) {
      return const EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No expenses yet',
        subtitle: 'Tap + to add one manually or scan a receipt with AI.',
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total spending',
                      style: TextStyle(
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant)),
                  Text('₹${state.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
            itemCount: state.expenses.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final expense = state.expenses[i];
              return ExpenseTile(
                expense: expense,
                onTap: () => onEdit(expense),
                onDelete: () => onDelete(expense),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AddExpenseFab extends StatelessWidget {
  final void Function(dynamic expense) onAdded;
  const _AddExpenseFab({required this.onAdded});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      icon: const Icon(Icons.add),
      label: const Text('Add expense'),
      onPressed: () => _showAddOptions(context),
    );
  }

  void _showAddOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Add manually'),
              onTap: () async {
                Navigator.of(sheetContext).pop();
                final expense = await Navigator.of(context).push<dynamic>(
                  MaterialPageRoute(
                      builder: (_) => const AddEditExpenseScreen()),
                );
                if (expense != null) onAdded(expense);
              },
            ),
            ListTile(
              leading: const Icon(Icons.auto_awesome, color: AppTheme.aiAccent),
              title: const Text('Scan receipt with AI'),
              subtitle: const Text('Auto-fill from a photo'),
              onTap: () async {
                Navigator.of(sheetContext).pop();
                final expense = await Navigator.of(context).push<dynamic>(
                  MaterialPageRoute(builder: (_) => const ReceiptScanScreen()),
                );
                if (expense != null) onAdded(expense);
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
