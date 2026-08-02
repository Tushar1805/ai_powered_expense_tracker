import 'package:equatable/equatable.dart';
import 'package:expense_tracker/core/constants/app_categories.dart';

/// What the AI model gave us back for a receipt image, BEFORE the user
/// has reviewed/edited it. Fields are nullable on purpose — Feature 1
/// explicitly requires handling "invalid or incomplete AI responses
/// gracefully", so the extraction result must be able to represent a
/// partial read (e.g. amount found, date missing).
class ReceiptScanResult extends Equatable {
  final String? merchant;
  final double? amount;
  final DateTime? date;
  final ExpenseCategory? category;

  /// True if the AI could not produce usable JSON at all (e.g. blurry
  /// image, non-receipt image, network garble). The UI shows a clear
  /// "couldn't read this receipt" state and lets the user fill manually.
  final bool isUnreadable;

  /// Raw text returned by the model, kept only for a debug/"why" affordance.
  final String? rawResponse;

  const ReceiptScanResult({
    this.merchant,
    this.amount,
    this.date,
    this.category,
    this.isUnreadable = false,
    this.rawResponse,
  });

  factory ReceiptScanResult.unreadable([String? raw]) =>
      ReceiptScanResult(isUnreadable: true, rawResponse: raw);

  bool get isComplete => merchant != null && amount != null && date != null && category != null;

  @override
  List<Object?> get props => [merchant, amount, date, category, isUnreadable, rawResponse];
}
