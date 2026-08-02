import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:expense_tracker/core/config/ai_config.dart';
import 'package:expense_tracker/core/constants/app_categories.dart';
import 'package:expense_tracker/domain/entities/expense.dart';
import 'package:expense_tracker/domain/entities/receipt_scan_result.dart';

/// Provider-agnostic wrapper: builds the right HTTP request for
/// whichever provider is configured (OpenAI or Gemini) and normalizes
/// both responses into the same domain-shaped result. Swapping providers
/// is a config change (.env), not a code change anywhere else in the app.
class AiRemoteDataSource {
  static const _receiptPrompt = '''
You are a receipt-reading assistant. Look at the receipt image and extract:
- merchant (store/business name)
- date (the transaction date, in YYYY-MM-DD format)
- amount (the final total paid, as a plain number, no currency symbol)
- category (one of: Food, Shopping, Travel, Utilities, Entertainment, Others)

Respond with ONLY a compact JSON object, no markdown, no explanation, in exactly this shape:
{"merchant": "...", "date": "YYYY-MM-DD", "amount": 0.00, "category": "..."}

If a field cannot be read from the image, set it to null. If the image is not a receipt at all
or is unreadable, respond with exactly: {"unreadable": true}
''';

  Future<Map<String, dynamic>> extractReceiptJson(List<int> imageBytes) async {
    switch (AiConfig.provider) {
      case AiProvider.openai:
        return _openAiVision(imageBytes);
      case AiProvider.gemini:
        return _geminiVision(imageBytes);
    }
  }

  Future<String> generateNarrative(String prompt) async {
    switch (AiConfig.provider) {
      case AiProvider.openai:
        return _openAiText(prompt);
      case AiProvider.gemini:
        return _geminiText(prompt);
    }
  }

  // ---------------- OpenAI ----------------

  Future<Map<String, dynamic>> _openAiVision(List<int> imageBytes) async {
    final base64Image = base64Encode(imageBytes);
    final uri = Uri.parse('https://api.openai.com/v1/chat/completions');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${AiConfig.openAiKey}',
      },
      body: jsonEncode({
        'model': AiConfig.openAiModel,
        'messages': [
          {
            'role': 'user',
            'content': [
              {'type': 'text', 'text': _receiptPrompt},
              {
                'type': 'image_url',
                'image_url': {'url': 'data:image/jpeg;base64,$base64Image'},
              },
            ],
          },
        ],
        'max_tokens': 300,
        'temperature': 0,
      }),
    );

    if (response.statusCode != 200) {
      throw AiHttpException('OpenAI request failed (${response.statusCode}): ${response.body}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final content = body['choices']?[0]?['message']?['content'] as String?;
    return _parseJsonContent(content);
  }

  Future<String> _openAiText(String prompt) async {
    final uri = Uri.parse('https://api.openai.com/v1/chat/completions');
    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${AiConfig.openAiKey}',
      },
      body: jsonEncode({
        'model': AiConfig.openAiModel,
        'messages': [
          {'role': 'user', 'content': prompt},
        ],
        'max_tokens': 500,
        'temperature': 0.4,
      }),
    );

    if (response.statusCode != 200) {
      throw AiHttpException('OpenAI request failed (${response.statusCode}): ${response.body}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return (body['choices']?[0]?['message']?['content'] as String?)?.trim() ?? '';
  }

  // ---------------- Gemini ----------------

  Future<Map<String, dynamic>> _geminiVision(List<int> imageBytes) async {
    final base64Image = base64Encode(imageBytes);
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/${AiConfig.geminiModel}:generateContent?key=${AiConfig.geminiKey}',
    );

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': _receiptPrompt},
              {
                'inline_data': {'mime_type': 'image/jpeg', 'data': base64Image},
              },
            ],
          },
        ],
        'generationConfig': {'temperature': 0},
      }),
    );

    if (response.statusCode != 200) {
      throw AiHttpException('Gemini request failed (${response.statusCode}): ${response.body}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final content = body['candidates']?[0]?['content']?['parts']?[0]?['text'] as String?;
    return _parseJsonContent(content);
  }

  Future<String> _geminiText(String prompt) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/${AiConfig.geminiModel}:generateContent?key=${AiConfig.geminiKey}',
    );
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt},
            ],
          },
        ],
        'generationConfig': {'temperature': 0.4},
      }),
    );

    if (response.statusCode != 200) {
      throw AiHttpException('Gemini request failed (${response.statusCode}): ${response.body}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return (body['candidates']?[0]?['content']?['parts']?[0]?['text'] as String?)?.trim() ?? '';
  }

  // ---------------- Shared parsing ----------------

  /// The model is asked to return ONLY JSON, but real-world responses
  /// sometimes wrap it in ```json fences or add stray whitespace/prose.
  /// This strips known wrappers before decoding, and throws a typed
  /// exception (rather than letting FormatException bubble raw) so the
  /// repository can turn it into a graceful "unreadable" result.
  Map<String, dynamic> _parseJsonContent(String? content) {
    if (content == null || content.trim().isEmpty) {
      throw const AiMalformedResponseException('Empty AI response');
    }
    var cleaned = content.trim();
    if (cleaned.startsWith('```')) {
      cleaned = cleaned.replaceAll(RegExp(r'^```json'), '').replaceAll(RegExp(r'^```'), '');
      cleaned = cleaned.replaceAll(RegExp(r'```\$'), '').trim();
    }
    // Some models add trailing commentary after the JSON object — take
    // just the outermost {...} block defensively.
    final start = cleaned.indexOf('{');
    final end = cleaned.lastIndexOf('}');
    if (start == -1 || end == -1 || end < start) {
      throw AiMalformedResponseException('No JSON object found in AI response: $cleaned');
    }
    cleaned = cleaned.substring(start, end + 1);

    try {
      final decoded = jsonDecode(cleaned);
      if (decoded is! Map<String, dynamic>) {
        throw const AiMalformedResponseException('AI response JSON was not an object');
      }
      return decoded;
    } on FormatException catch (e) {
      throw AiMalformedResponseException('Could not parse AI response as JSON: $e');
    }
  }
}

class AiHttpException implements Exception {
  final String message;
  const AiHttpException(this.message);
  @override
  String toString() => message;
}

class AiMalformedResponseException implements Exception {
  final String message;
  const AiMalformedResponseException(this.message);
  @override
  String toString() => message;
}

/// Helper used by the repository to turn the raw decoded JSON map into
/// a domain [ReceiptScanResult], isolating "which JSON keys the prompt
/// promised" from the repository's error-handling flow.
ReceiptScanResult receiptResultFromJson(Map<String, dynamic> json) {
  if (json['unreadable'] == true) {
    return ReceiptScanResult.unreadable(json.toString());
  }

  DateTime? parsedDate;
  final rawDate = json['date'];
  if (rawDate is String && rawDate.isNotEmpty && rawDate.toLowerCase() != 'null') {
    parsedDate = DateTime.tryParse(rawDate);
  }

  double? parsedAmount;
  final rawAmount = json['amount'];
  if (rawAmount is num) {
    parsedAmount = rawAmount.toDouble();
  } else if (rawAmount is String) {
    parsedAmount = double.tryParse(rawAmount.replaceAll(RegExp(r'[^0-9.]'), ''));
  }

  final rawMerchant = json['merchant'];
  final merchant = (rawMerchant is String && rawMerchant.trim().isNotEmpty && rawMerchant.toLowerCase() != 'null')
      ? rawMerchant.trim()
      : null;

  final rawCategory = json['category'] as String?;

  return ReceiptScanResult(
    merchant: merchant,
    amount: parsedAmount,
    date: parsedDate,
    category: rawCategory != null ? ExpenseCategory.fromLoose(rawCategory) : null,
    rawResponse: json.toString(),
  );
}

/// Builds the prompt for Feature B from already-computed local stats,
/// so the model only has to write prose, not do arithmetic.
String buildInsightsPrompt({
  required List<Expense> expenses,
  required Map<String, double> categoryBreakdown,
  required double totalSpending,
}) {
  final breakdownLines = categoryBreakdown.entries.map((e) => '- ${e.key}: ₹${e.value.toStringAsFixed(2)}').join('\n');
  final recentSample = expenses.take(20).map((e) => '${e.date.toIso8601String().split('T').first} | ${e.merchant} | ${e.category.label} | ₹${e.amount.toStringAsFixed(2)}').join('\n');

  return '''
You are a personal finance assistant. Using the data below (already computed, do not recalculate totals),
write a short natural-language spending report for the user. Include:
1. A one-line overview of total spending.
2. A category-wise breakdown callout (highlight the top 1-2 categories).
3. A mention of the largest/notable expense(s).
4. A short note on any visible spending trend from the transaction list.
5. Exactly one specific, actionable recommendation (e.g. "consider setting a monthly budget for X").

Keep it under 120 words, plain text, no markdown headers, friendly and direct tone.

Total spending: ₹${totalSpending.toStringAsFixed(2)}

Category breakdown:
$breakdownLines

Recent transactions (date | merchant | category | amount):
$recentSample
''';
}
