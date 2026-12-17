import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

/// Drift database schema and connection shared by repositories.
class AppDatabase extends GeneratedDatabase {
  AppDatabase({QueryExecutor? executor})
    : super(executor ?? driftDatabase(name: 'smart_expenses'));

  @override
  int get schemaVersion => 1;

  @override
  Iterable<TableInfo> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async {
      await customStatement('''
        CREATE TABLE transactions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          amountMinor INTEGER CHECK (amountMinor IS NULL OR amountMinor > 0),
          currency TEXT NOT NULL,
          categoryId TEXT NOT NULL,
          merchant TEXT,
          note TEXT,
          occurredAt TEXT NOT NULL,
          source TEXT NOT NULL CHECK (source IN ('manual', 'text', 'receipt')),
          receiptImagePath TEXT,
          rawInput TEXT,
          aiConfidence REAL,
          status TEXT NOT NULL DEFAULT 'saved'
            CHECK (status IN ('saved', 'pending')),
          createdAt TEXT NOT NULL,
          updatedAt TEXT NOT NULL
        )
      ''');
      await customStatement('''
        CREATE TABLE categories (
          id TEXT PRIMARY KEY,
          nameKey TEXT NOT NULL,
          icon TEXT NOT NULL,
          colorValue INTEGER NOT NULL,
          isDefault INTEGER NOT NULL DEFAULT 1
        )
      ''');
      await customStatement('''
        CREATE TABLE budgets (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          categoryId TEXT,
          monthKey TEXT NOT NULL,
          limitMinor INTEGER NOT NULL CHECK (limitMinor > 0),
          UNIQUE(categoryId, monthKey)
        )
      ''');
      await customStatement('''
        CREATE TABLE ai_reports (
          monthKey TEXT PRIMARY KEY,
          reportJson TEXT NOT NULL,
          createdAt TEXT NOT NULL
        )
      ''');
      await customStatement('''
        CREATE TABLE settings (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL
        )
      ''');
      await customStatement(
        'CREATE INDEX transactions_occurred_at ON transactions(occurredAt)',
      );
      await customStatement(
        'CREATE INDEX transactions_category ON transactions(categoryId)',
      );
      for (final category in const [
        ['food', 'food', 'restaurant', 0xFFE97654],
        ['transport', 'transport', 'directions_car', 0xFF4285A4],
        ['groceries', 'groceries', 'shopping_basket', 0xFF66A182],
        ['bills', 'bills', 'receipt_long', 0xFF8C76B5],
        ['health', 'health', 'health_and_safety', 0xFFE36B83],
        ['education', 'education', 'school', 0xFFCA9D3F],
        ['shopping', 'shopping', 'shopping_bag', 0xFF917C6F],
        ['entertainment', 'entertainment', 'movie', 0xFF748BC2],
        ['other', 'other', 'category', 0xFF78909C],
      ]) {
        await customStatement(
          'INSERT INTO categories(id, nameKey, icon, colorValue) VALUES (?, ?, ?, ?)',
          [
            Variable.withString(category[0] as String),
            Variable.withString(category[1] as String),
            Variable.withString(category[2] as String),
            Variable.withInt(category[3] as int),
          ],
        );
      }
      await customStatement(
        "INSERT INTO settings(key, value) VALUES ('currency', 'LYD'), ('locale', 'en'), ('theme', 'system')",
      );
    },
  );
}
