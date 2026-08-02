import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Thin wrapper around a single sqflite [Database] instance.
/// Only this class knows about SQL — everything above it (datasources)
/// talks in Maps, everything above that (repositories) talks in entities.
class AppDatabase {
  AppDatabase._internal();
  static final AppDatabase instance = AppDatabase._internal();

  static const _dbName = 'expense_tracker.db';
  static const _dbVersion = 1;

  static const tableExpenses = 'expenses';

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableExpenses (
            id TEXT PRIMARY KEY,
            merchant TEXT NOT NULL,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            date TEXT NOT NULL,
            note TEXT,
            source TEXT NOT NULL DEFAULT 'manual',
            createdAt TEXT NOT NULL
          )
        ''');
        await db.execute('CREATE INDEX idx_expenses_date ON $tableExpenses (date)');
        await db.execute('CREATE INDEX idx_expenses_category ON $tableExpenses (category)');
      },
    );
  }
}
