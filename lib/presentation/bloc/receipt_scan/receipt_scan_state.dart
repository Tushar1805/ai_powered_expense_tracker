part of 'receipt_scan_bloc.dart';

enum ReceiptScanStatus { idle, scanning, reviewReady, unreadable, error }

class ReceiptScanState extends Equatable {
  final ReceiptScanStatus status;
  final String? imagePath;

  // Editable draft fields — populated from AI, then mutated by the user.
  final String? merchant;
  final double? amount;
  final DateTime? date;
  final ExpenseCategory? category;

  final String? errorMessage;

  const ReceiptScanState({
    this.status = ReceiptScanStatus.idle,
    this.imagePath,
    this.merchant,
    this.amount,
    this.date,
    this.category,
    this.errorMessage,
  });

  bool get canSave =>
      status == ReceiptScanStatus.reviewReady &&
      merchant != null &&
      merchant!.trim().isNotEmpty &&
      amount != null &&
      amount! > 0 &&
      date != null &&
      category != null;

  ReceiptScanState copyWith({
    ReceiptScanStatus? status,
    String? imagePath,
    Object? merchant = _unset,
    Object? amount = _unset,
    Object? date = _unset,
    Object? category = _unset,
    String? errorMessage,
  }) {
    return ReceiptScanState(
      status: status ?? this.status,
      imagePath: imagePath ?? this.imagePath,
      merchant: merchant == _unset ? this.merchant : merchant as String?,
      amount: amount == _unset ? this.amount : amount as double?,
      date: date == _unset ? this.date : date as DateTime?,
      category: category == _unset ? this.category : category as ExpenseCategory?,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, imagePath, merchant, amount, date, category, errorMessage];
}

/// Sentinel used to distinguish "field not passed to copyWith" from
/// "field explicitly set to null" (e.g. clearing the date).
const _unset = Object();
