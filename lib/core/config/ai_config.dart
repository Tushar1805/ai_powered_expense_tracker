import 'package:flutter_dotenv/flutter_dotenv.dart';

enum AiProvider { openai, gemini }

/// Central place that reads .env once and exposes typed config.
/// Keeping provider selection here means the datasource layer never
/// needs to know how the key was loaded.
class AiConfig {
  AiConfig._();

  static AiProvider get provider {
    final raw = dotenv.env['AI_PROVIDER']?.toLowerCase().trim();
    return raw == 'gemini' ? AiProvider.gemini : AiProvider.openai;
  }

  static String get openAiKey => dotenv.env['OPENAI_API_KEY'] ?? '';
  static String get openAiModel => dotenv.env['OPENAI_MODEL'] ?? 'gpt-4o-mini';

  static String get geminiKey => dotenv.env['GEMINI_API_KEY'] ?? '';
  static String get geminiModel =>
      dotenv.env['GEMINI_MODEL'] ?? 'gemini-3.6-flash';

  static bool get isConfigured {
    switch (provider) {
      case AiProvider.openai:
        return openAiKey.isNotEmpty &&
            !openAiKey.contains('your-key-here') &&
            !openAiKey.contains('your key here');
      case AiProvider.gemini:
        return geminiKey.isNotEmpty && !geminiKey.contains('your-key-here');
    }
  }
}
