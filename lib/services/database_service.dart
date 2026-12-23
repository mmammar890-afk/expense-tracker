import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/expense.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'expenses.db');
    return openDatabase(
      path,
      version: 2, // v2 adds the users + session tables (login feature)
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS expenses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            description TEXT DEFAULT '',
            date TEXT NOT NULL,
            created_at TEXT DEFAULT (datetime('now'))
          )
        ''');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS budgets (
            category TEXT PRIMARY KEY,
            monthly_limit REAL NOT NULL
          )
        ''');
        await _createAuthTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Existing installs (version 1) get the new auth tables.
        if (oldVersion < 2) {
          await _createAuthTables(db);
        }
      },
    );
  }

  Future<void> _createAuthTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        salt TEXT NOT NULL,
        password_hash TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS session (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  /// [month] format: yyyy-MM
  Future<List<Expense>> getExpenses(String month) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT * FROM expenses WHERE substr(date, 1, 7) = ? '
      'ORDER BY date DESC, created_at DESC, id DESC',
      [month],
    );
    return rows.map(Expense.fromMap).toList();
  }

  Future<void> addExpense(Expense e) async {
    final db = await database;
    await db.insert('expenses', {
      'amount': e.amount,
      'category': e.category,
      'description': e.description,
      'date': e.date,
    });
  }

  Future<void> updateExpense(Expense e) async {
    final db = await database;
    await db.update(
      'expenses',
      {
        'amount': e.amount,
        'category': e.category,
        'description': e.description,
        'date': e.date,
      },
      where: 'id = ?',
      whereArgs: [e.id],
    );
  }

  Future<void> deleteExpense(int id) async {
    final db = await database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, double>> getBudgets() async {
    final db = await database;
    final rows = await db.query('budgets');
    return {
      for (final r in rows)
        r['category'] as String: (r['monthly_limit'] as num).toDouble(),
    };
  }

  Future<void> setBudget(String category, double limit) async {
    final db = await database;
    await db.insert(
      'budgets',
      {'category': category, 'monthly_limit': limit},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<CategoryTotal>> getMonthlyStats(String month) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT category, SUM(amount) AS total FROM expenses '
      'WHERE substr(date, 1, 7) = ? GROUP BY category ORDER BY total DESC',
      [month],
    );
    return rows
        .map((r) => CategoryTotal(
              r['category'] as String,
              (r['total'] as num).toDouble(),
            ))
        .toList();
  }
}
