import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:expense_tracker/core/di/injector.dart';
import 'package:expense_tracker/core/constants/app_categories.dart';
import 'package:expense_tracker/core/theme/app_theme.dart';
import 'package:expense_tracker/domain/entities/expense.dart';
import 'package:expense_tracker/presentation/bloc/insights/insights_bloc.dart';
import 'package:expense_tracker/presentation/widgets/empty_state.dart';

/// Feature B screen. Report generation is strictly on-demand (button
/// press), per the brief — nothing here auto-calls the AI on load.
class InsightsScreen extends StatelessWidget {
  final List<Expense> expenses;
  const InsightsScreen({super.key, required this.expenses});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<InsightsBloc>(),
      child: _InsightsView(expenses: expenses),
    );
  }
}

class _InsightsView extends StatelessWidget {
  final List<Expense> expenses;
  const _InsightsView({required this.expenses});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InsightsBloc, InsightsState>(
      builder: (context, state) {
        if (expenses.isEmpty) {
          return const EmptyState(
            icon: Icons.insights_outlined,
            title: 'Nothing to analyze yet',
            subtitle:
                'Add a few expenses first, then come back for AI-powered insights.',
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Spending Insights',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(
                      'Generate an AI summary of your spending patterns, trends, and a recommendation — on demand.',
                      style: TextStyle(
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                            backgroundColor:
                                AppTheme.aiAccent.withValues(alpha: 0.1),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12)),
                        onPressed: state.status == InsightsStatus.generating
                            ? null
                            : () => context
                                .read<InsightsBloc>()
                                .add(InsightsGenerateRequested(expenses)),
                        icon: state.status == InsightsStatus.generating
                            ? const SizedBox(
                                height: 16,
                                width: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.auto_awesome),
                        label: Text(state.status == InsightsStatus.generating
                            ? 'Analyzing…'
                            : 'Generate report'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (state.status == InsightsStatus.error)
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                      state.errorMessage ?? 'Could not generate insights.',
                      style: TextStyle(color: Colors.red.shade700)),
                ),
              ),
            if (state.status == InsightsStatus.ready &&
                state.insight != null) ...[
              _CategoryBreakdownChart(
                  breakdown: state.insight!.categoryBreakdown),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.auto_awesome,
                              size: 18, color: AppTheme.aiAccent),
                          SizedBox(width: 8),
                          Text('AI Report',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(state.insight!.narrative,
                          style: const TextStyle(height: 1.4)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Largest expenses',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...state.insight!.largestExpenses.map(
                        (e) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                  child: Text('${e.merchant} · ${e.category}')),
                              Text('₹${e.amount.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _CategoryBreakdownChart extends StatelessWidget {
  final Map<String, double> breakdown;
  const _CategoryBreakdownChart({required this.breakdown});

  @override
  Widget build(BuildContext context) {
    final entries = breakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final colors = entries
        .map((entry) => categoryColor(ExpenseCategory.fromLoose(entry.key)))
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Category breakdown',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(
              height: 180,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 36,
                  sections: [
                    for (var i = 0; i < entries.length; i++)
                      PieChartSectionData(
                        value: entries[i].value,
                        color: colors[i % colors.length],
                        title: '',
                        radius: 50,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                for (var i = 0; i < entries.length; i++)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                              color: colors[i % colors.length],
                              shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text(
                          '${entries[i].key} · ₹${entries[i].value.toStringAsFixed(0)}',
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
