import 'package:expense_tracker/core/utils/result.dart';
import 'package:expense_tracker/domain/entities/expense.dart';
import 'package:expense_tracker/domain/entities/spending_insight.dart';
import 'package:expense_tracker/domain/repositories/ai_repository.dart';

/// Feature B, orchestrated here rather than in the BLoC so it's unit
/// testable in isolation and the BLoC stays a thin state-forwarder.
///
/// Design decision: totals/breakdowns/largest-expenses are computed
/// deterministically in Dart (not by the AI) and only the prose summary
/// + recommendation is delegated to the model. This avoids the AI
/// hallucinating numbers and keeps the on-screen figures trustworthy
/// even if the AI call fails — see [call] fallback path.
class GenerateInsightsUseCase {
  final AiRepository _aiRepository;
  GenerateInsightsUseCase(this._aiRepository);

  Future<Result<SpendingInsight>> call(List<Expense> expenses) async {
    if (expenses.isEmpty) {
      return const Result.failure(
        AppFailure('Add some expenses first — there\'s nothing to analyze yet.'),
      );
    }

    final total = expenses.fold<double>(0, (sum, e) => sum + e.amount);

    final breakdown = <String, double>{};
    for (final e in expenses) {
      breakdown.update(e.category.label, (v) => v + e.amount, ifAbsent: () => e.amount);
    }

    final sorted = [...expenses]..sort((a, b) => b.amount.compareTo(a.amount));
    final largest = sorted
        .take(5)
        .map((e) => InsightExpenseRef(merchant: e.merchant, amount: e.amount, category: e.category.label))
        .toList();

    final narrativeResult = await _aiRepository.generateSpendingNarrative(
      expenses: expenses,
      categoryBreakdown: breakdown,
      totalSpending: total,
    );

    return narrativeResult.when(
      success: (narrative) => Result.success(SpendingInsight(
        narrative: narrative,
        totalSpending: total,
        categoryBreakdown: breakdown,
        largestExpenses: largest,
        generatedAt: DateTime.now(),
      )),
      // Graceful degradation: if the AI call fails (no key, offline, etc.)
      // still surface a locally-built factual summary instead of blocking
      // the whole feature on an external dependency.
      failure: (f) => Result.success(SpendingInsight(
        narrative: _fallbackNarrative(total, breakdown, largest),
        totalSpending: total,
        categoryBreakdown: breakdown,
        largestExpenses: largest,
        generatedAt: DateTime.now(),
      )),
    );
  }

  String _fallbackNarrative(
    double total,
    Map<String, double> breakdown,
    List<InsightExpenseRef> largest,
  ) {
    final topCategory = breakdown.entries.isEmpty
        ? 'Others'
        : (breakdown.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
    final topExpense = largest.isNotEmpty ? largest.first : null;
    final buffer = StringBuffer()
      ..writeln('AI narrative unavailable right now, showing a computed summary instead.')
      ..writeln()
      ..writeln('You spent a total of ₹${total.toStringAsFixed(2)} across ${breakdown.length} categories.')
      ..writeln('Your top spending category is $topCategory.');
    if (topExpense != null) {
      buffer.writeln(
        'Your single largest expense was ₹${topExpense.amount.toStringAsFixed(2)} at ${topExpense.merchant}.',
      );
    }
    buffer.writeln('Tip: set a monthly budget for $topCategory to keep it in check.');
    return buffer.toString();
  }
}
