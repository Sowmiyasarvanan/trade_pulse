
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../constants/app_constants.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);

    return openDatabase(
      path,
      version: AppConstants.dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE watchlists (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE watchlist_stocks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        watchlist_id INTEGER NOT NULL,
        symbol TEXT NOT NULL,
        position INTEGER NOT NULL DEFAULT 0,
        UNIQUE(watchlist_id, symbol),
        FOREIGN KEY(watchlist_id)
          REFERENCES watchlists(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE holdings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        symbol TEXT NOT NULL UNIQUE,
        quantity INTEGER NOT NULL,
        avg_buy_price_paise INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE wallet (
        id INTEGER PRIMARY KEY,
        balance_paise INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        symbol TEXT NOT NULL,
        side TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        execution_price_paise INTEGER NOT NULL,
        order_value_paise INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.insert('wallet', {
      'id': 1,
      'balance_paise': AppConstants.initialWalletBalancePaise,
    });

    await db.insert('watchlists', {
      'name': 'My Watchlist',
    });
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
