import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:expense_tracker/core/di/injector.dart';
import 'package:expense_tracker/core/theme/app_theme.dart';
import 'package:expense_tracker/presentation/screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // .env is optional at runtime — if missing, AiConfig.isConfigured simply
  // returns false and AI features show a clear "not configured" message
  // instead of crashing the whole app on boot.
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    dotenv.testLoad(fileInput: 'AI_PROVIDER=openai\nOPENAI_API_KEY=\n');
  }

  await setupDependencyInjection();

  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}
