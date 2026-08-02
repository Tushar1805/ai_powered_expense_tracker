import 'package:expense_tracker/core/config/ai_config.dart';
import 'package:expense_tracker/core/utils/result.dart';
import 'package:expense_tracker/data/datasources/ai_remote_datasource.dart';
import 'package:expense_tracker/domain/entities/expense.dart';
import 'package:expense_tracker/domain/entities/receipt_scan_result.dart';
import 'package:expense_tracker/domain/repositories/ai_repository.dart';

class AiRepositoryImpl implements AiRepository {
  final AiRemoteDataSource _remote;
  AiRepositoryImpl(this._remote);

  @override
  Future<Result<ReceiptScanResult>> extractReceiptData(
      List<int> imageBytes) async {
    if (!AiConfig.isConfigured) {
      return Result.failure(AppFailure.notConfigured(
        'No AI API key configured. Add OPENAI_API_KEY or GEMINI_API_KEY to your .env file.',
      ));
    }
    try {
      final json = await _remote.extractReceiptJson(imageBytes);
      return Result.success(receiptResultFromJson(json));
    } on AiMalformedResponseException catch (_) {
      return Result.success(ReceiptScanResult.unreadable());
    } on AiHttpException catch (e) {
      return Result.failure(AppFailure.network(e.message));
    } catch (e) {
      return Result.failure(
          AppFailure.network('Unexpected error contacting AI service: $e'));
    }
  }

  @override
  Future<Result<String>> generateSpendingNarrative({
    required List<Expense> expenses,
    required Map<String, double> categoryBreakdown,
    required double totalSpending,
  }) async {
    if (!AiConfig.isConfigured) {
      return Result.failure(
          AppFailure.notConfigured('No AI API key configured.'));
    }
    try {
      final prompt = buildInsightsPrompt(
        expenses: expenses,
        categoryBreakdown: categoryBreakdown,
        totalSpending: totalSpending,
      );
      final narrative = await _remote.generateNarrative(prompt);
      if (narrative.trim().isEmpty) {
        return Result.failure(
            AppFailure.aiParsing('AI returned an empty report.'));
      }
      return Result.success(narrative);
    } on AiHttpException catch (e) {
      return Result.failure(AppFailure.network(e.message));
    } catch (e) {
      return Result.failure(
          AppFailure.network('Unexpected error contacting AI service: $e'));
    }
  }
}
