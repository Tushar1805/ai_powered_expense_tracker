import 'package:get_it/get_it.dart';
import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/data/datasources/ai_remote_datasource.dart';
import 'package:expense_tracker/data/datasources/expense_local_datasource.dart';
import 'package:expense_tracker/data/repositories/ai_repository_impl.dart';
import 'package:expense_tracker/data/repositories/expense_repository_impl.dart';
import 'package:expense_tracker/domain/repositories/ai_repository.dart';
import 'package:expense_tracker/domain/repositories/expense_repository.dart';
import 'package:expense_tracker/domain/usecases/generate_insights_usecase.dart';
import 'package:expense_tracker/domain/usecases/scan_receipt_usecase.dart';
import 'package:expense_tracker/presentation/bloc/expense/expense_bloc.dart';
import 'package:expense_tracker/presentation/bloc/insights/insights_bloc.dart';
import 'package:expense_tracker/presentation/bloc/receipt_scan/receipt_scan_bloc.dart';

final sl = GetIt.instance;

/// One-time composition root. Called from main() before runApp so every
/// screen can simply do `sl<XBloc>()` without knowing how it was built.
Future<void> setupDependencyInjection() async {
  // Core
  sl.registerLazySingleton<AppDatabase>(() => AppDatabase.instance);

  // Data sources
  sl.registerLazySingleton<ExpenseLocalDataSource>(() => ExpenseLocalDataSource(sl()));
  sl.registerLazySingleton<AiRemoteDataSource>(() => AiRemoteDataSource());

  // Repositories
  sl.registerLazySingleton<ExpenseRepository>(() => ExpenseRepositoryImpl(sl()));
  sl.registerLazySingleton<AiRepository>(() => AiRepositoryImpl(sl()));

  // Use cases
  sl.registerLazySingleton(() => ScanReceiptUseCase(sl()));
  sl.registerLazySingleton(() => GenerateInsightsUseCase(sl()));

  // BLoCs (ViewModels) — factory so each screen gets a fresh instance.
  sl.registerFactory(() => ExpenseBloc(sl()));
  sl.registerFactory(() => ReceiptScanBloc(sl()));
  sl.registerFactory(() => InsightsBloc(sl()));
}
