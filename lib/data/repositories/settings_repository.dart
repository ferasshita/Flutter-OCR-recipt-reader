import 'package:drift/drift.dart';

import '../database/app_database.dart';

/// Reads and writes app preferences in the local database.
class SettingsRepository {
  SettingsRepository(this._database);
  final AppDatabase _database;

  Future<String> getValue(String key, {required String fallback}) async {
    final rows = await _database.customSelect(
      'SELECT value FROM settings WHERE key = ?',
      variables: [Variable.withString(key)],
    ).get();
    return rows.isEmpty ? fallback : rows.first.read<String>('value');
  }

  Future<void> setValue(String key, String value) async {
    await _database.customStatement(
      'INSERT INTO settings(key, value) VALUES (?, ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value',
      [Variable.withString(key), Variable.withString(value)],
    );
  }

  Future<void> setBudget(String? categoryId, String monthKey, int limitMinor) {
    if (limitMinor <= 0) throw ArgumentError.value(limitMinor, 'limitMinor');
    return _database.customStatement(
      'INSERT INTO budgets(categoryId, monthKey, limitMinor) VALUES (?, ?, ?) ON CONFLICT(categoryId, monthKey) DO UPDATE SET limitMinor = excluded.limitMinor',
      [
        Variable<String>(categoryId),
        Variable.withString(monthKey),
        Variable.withInt(limitMinor),
      ],
    );
  }

  Future<List<Map<String, Object?>>> getBudgets(String monthKey) async {
    final rows = await _database.customSelect(
      'SELECT categoryId, monthKey, limitMinor FROM budgets WHERE monthKey = ? ORDER BY categoryId',
      variables: [Variable.withString(monthKey)],
    ).get();
    return rows.map((row) => row.data).toList(growable: false);
  }
}
