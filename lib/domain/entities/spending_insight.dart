import 'package:equatable/equatable.dart';

/// Result of Feature B. `narrative` is the natural-language report the
/// brief asks for; the structured fields are computed locally (not by
/// the AI) so numbers shown to the user are always exact and reproducible,
/// while the AI is used for the parts that actually need language —
/// summarizing trends and phrasing a recommendation.
class SpendingInsight extends Equatable {
  final String narrative;
  final double totalSpending;
  final Map<String, double> categoryBreakdown;
  final List<InsightExpenseRef> largestExpenses;
  final DateTime generatedAt;

  const SpendingInsight({
    required this.narrative,
    required this.totalSpending,
    required this.categoryBreakdown,
    required this.largestExpenses,
    required this.generatedAt,
  });

  @override
  List<Object?> get props => [narrative, totalSpending, categoryBreakdown, largestExpenses, generatedAt];
}

class InsightExpenseRef extends Equatable {
  final String merchant;
  final double amount;
  final String category;

  const InsightExpenseRef({required this.merchant, required this.amount, required this.category});

  @override
  List<Object?> get props => [merchant, amount, category];
}
