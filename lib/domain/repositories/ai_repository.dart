import 'package:expense_tracker/core/utils/result.dart';
import 'package:expense_tracker/domain/entities/expense.dart';
import 'package:expense_tracker/domain/entities/receipt_scan_result.dart';
import 'package:expense_tracker/domain/entities/spending_insight.dart';

abstract class AiRepository {
  /// Feature 1: send a receipt image (bytes) to the configured AI model
  /// and get back structured fields.
  Future<Result<ReceiptScanResult>> extractReceiptData(List<int> imageBytes);

  /// Feature B: send a compact summary of transactions to the AI model
  /// and get back a natural-language spending report.
  Future<Result<String>> generateSpendingNarrative({
    required List<Expense> expenses,
    required Map<String, double> categoryBreakdown,
    required double totalSpending,
  });
}
