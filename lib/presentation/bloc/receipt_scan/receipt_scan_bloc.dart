import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:expense_tracker/core/constants/app_categories.dart';
import 'package:expense_tracker/domain/usecases/scan_receipt_usecase.dart';

part 'receipt_scan_event.dart';
part 'receipt_scan_state.dart';

/// Drives the receipt-scan → review → (hand-off to save) flow.
/// Deliberately does NOT talk to [ExpenseRepository] itself — saving is
/// the review screen building an [Expense] from this state and dispatching
/// [ExpenseAdded] on the [ExpenseBloc]. Keeps each BLoC single-purpose.
class ReceiptScanBloc extends Bloc<ReceiptScanEvent, ReceiptScanState> {
  final ScanReceiptUseCase _scanReceiptUseCase;

  ReceiptScanBloc(this._scanReceiptUseCase) : super(const ReceiptScanState()) {
    on<ReceiptImageSelected>(_onImageSelected);
    on<ReceiptFieldEdited>(_onFieldEdited);
    on<ReceiptScanReset>((event, emit) => emit(const ReceiptScanState()));
  }

  Future<void> _onImageSelected(ReceiptImageSelected event, Emitter<ReceiptScanState> emit) async {
    emit(state.copyWith(status: ReceiptScanStatus.scanning, imagePath: event.imagePath));

    final result = await _scanReceiptUseCase(event.imageBytes);

    result.when(
      success: (data) {
        if (data.isUnreadable) {
          // Requirement: handle invalid/incomplete AI responses gracefully —
          // fall through to a blank, manually-fillable review form instead
          // of an error dead-end.
          emit(state.copyWith(
            status: ReceiptScanStatus.unreadable,
            merchant: null,
            amount: null,
            date: DateTime.now(),
            category: ExpenseCategory.others,
          ));
          return;
        }
        emit(state.copyWith(
          status: ReceiptScanStatus.reviewReady,
          merchant: data.merchant,
          amount: data.amount,
          date: data.date ?? DateTime.now(),
          category: data.category ?? ExpenseCategory.others,
        ));
      },
      failure: (f) => emit(state.copyWith(status: ReceiptScanStatus.error, errorMessage: f.message)),
    );
  }

  void _onFieldEdited(ReceiptFieldEdited event, Emitter<ReceiptScanState> emit) {
    emit(state.copyWith(
      status: ReceiptScanStatus.reviewReady,
      merchant: event.merchant ?? state.merchant,
      amount: event.amount ?? state.amount,
      date: event.date ?? state.date,
      category: event.category ?? state.category,
    ));
  }
}
