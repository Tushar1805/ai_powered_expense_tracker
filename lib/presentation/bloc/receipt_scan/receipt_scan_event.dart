part of 'receipt_scan_bloc.dart';

sealed class ReceiptScanEvent extends Equatable {
  const ReceiptScanEvent();
  @override
  List<Object?> get props => [];
}

/// Triggered right after the user picks/captures an image.
class ReceiptImageSelected extends ReceiptScanEvent {
  final List<int> imageBytes;
  final String imagePath;
  const ReceiptImageSelected(this.imageBytes, this.imagePath);
  @override
  List<Object?> get props => [imageBytes, imagePath];
}

/// User edits a field on the review form before saving — keeps the
/// "review and edit extracted values before saving" requirement explicit
/// in the state machine rather than bolted onto a plain form widget.
class ReceiptFieldEdited extends ReceiptScanEvent {
  final String? merchant;
  final double? amount;
  final DateTime? date;
  final ExpenseCategory? category;
  const ReceiptFieldEdited({this.merchant, this.amount, this.date, this.category});
  @override
  List<Object?> get props => [merchant, amount, date, category];
}

class ReceiptScanReset extends ReceiptScanEvent {
  const ReceiptScanReset();
}
