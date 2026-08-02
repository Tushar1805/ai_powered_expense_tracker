import 'package:expense_tracker/core/constants/app_categories.dart';
import 'package:expense_tracker/core/utils/result.dart';
import 'package:expense_tracker/domain/entities/receipt_scan_result.dart';
import 'package:expense_tracker/domain/repositories/ai_repository.dart';

/// Encapsulates the "review before save" business rule from the brief:
/// even a fully-extracted receipt is never auto-saved — this use case
/// only ever returns a *proposed* result for the user to confirm/edit.
/// It also normalizes whatever loose category string the AI returned
/// onto our closed category set, so the UI never has to deal with
/// arbitrary AI text.
class ScanReceiptUseCase {
  final AiRepository _aiRepository;
  ScanReceiptUseCase(this._aiRepository);

  Future<Result<ReceiptScanResult>> call(List<int> imageBytes) async {
    if (imageBytes.isEmpty) {
      return const Result.failure(
        AppFailure('Selected image appears to be empty. Please pick another photo.'),
      );
    }

    final result = await _aiRepository.extractReceiptData(imageBytes);

    return result.when(
      success: (data) {
        if (data.isUnreadable) return Result.success(data);
        // Re-normalize category defensively even if the datasource already
        // did it, so this use case's contract holds regardless of datasource.
        final normalized = ReceiptScanResult(
          merchant: data.merchant,
          amount: data.amount,
          date: data.date,
          category: data.category ?? ExpenseCategory.others,
          isUnreadable: false,
          rawResponse: data.rawResponse,
        );
        return Result.success(normalized);
      },
      failure: (f) => Result.failure(f),
    );
  }
}
