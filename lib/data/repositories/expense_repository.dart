import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';

import '../../features/ai/domain/parsed_transaction.dart';
import '../../features/transactions/domain/expense_category.dart';
import '../../features/transactions/domain/transaction.dart';
import '../database/app_database.dart';

/// Stores expenses and provides a reactive transaction stream.
class ExpenseRepository {
  ExpenseRepository(this._database);

  final AppDatabase _database;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  Stream<List<ExpenseTransaction>> watchTransactions() async* {
    yield await getTransactions();
    await for (final _ in _changes.stream) {
      yield await getTransactions();
    }
  }

  Future<List<ExpenseTransaction>> getTransactions() async {
    final rows = await _database.customSelect(
      'SELECT * FROM transactions ORDER BY occurredAt DESC, id DESC',
    ).get();
    return rows.map(_mapTransaction).toList(growable: false);
  }

  Future<List<ExpenseTransaction>> getPendingTransactions() async {
    final rows = await _database.customSelect(
      "SELECT * FROM transactions WHERE status = 'pending' ORDER BY createdAt DESC",
    ).get();
    return rows.map(_mapTransaction).toList(growable: false);
  }

  Future<int> saveExpense(
    ParsedTransaction parsed, {
    required String source,
    String? rawInput,
    String? receiptImagePath,
    String status = 'saved',
  }) async {
    final now = DateTime.now().toUtc().toIso8601String();
    final id = await _database.customInsert(
      '''
      INSERT INTO transactions
      (amountMinor, currency, categoryId, merchant, note, occurredAt, source,
       receiptImagePath, rawInput, aiConfidence, status, createdAt, updatedAt)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''',
      variables: [
        Variable.withInt(parsed.amountMinor),
        Variable.withString(parsed.currency),
        Variable.withString(parsed.category.name),
        Variable<String>(parsed.merchant),
        Variable<String>(parsed.note),
        Variable.withString(parsed.occurredAt.toUtc().toIso8601String()),
        Variable.withString(source),
        Variable<String>(receiptImagePath),
        Variable<String>(rawInput),
        Variable<double>(parsed.confidence),
        Variable.withString(status),
        Variable.withString(now),
        Variable.withString(now),
      ],
    );
    _changes.add(null);
    return id;
  }

  Future<int> savePendingReceipt({
    required String receiptImagePath,
    String? rawInput,
  }) async {
    final now = DateTime.now().toUtc().toIso8601String();
    final id = await _database.customInsert(
      '''
      INSERT INTO transactions
      (amountMinor, currency, categoryId, occurredAt, source, receiptImagePath,
       rawInput, status, createdAt, updatedAt)
      VALUES (NULL, 'LYD', 'other', ?, 'receipt', ?, ?, 'pending', ?, ?)
      ''',
      variables: [
        Variable.withString(now),
        Variable.withString(receiptImagePath),
        Variable<String>(rawInput),
        Variable.withString(now),
        Variable.withString(now),
      ],
    );
    _changes.add(null);
    return id;
  }

  Future<void> completePending(
    int id,
    ParsedTransaction parsed, {
    required String rawInput,
  }) async {
    final now = DateTime.now().toUtc().toIso8601String();
    await _database.customUpdate(
      '''
      UPDATE transactions
      SET amountMinor = ?, currency = ?, categoryId = ?, merchant = ?,
          note = ?, occurredAt = ?, rawInput = ?, status = 'saved',
          aiConfidence = ?, updatedAt = ?
      WHERE id = ? AND status = 'pending'
      ''',
      variables: [
        Variable.withInt(parsed.amountMinor),
        Variable.withString(parsed.currency),
        Variable.withString(parsed.category.name),
        Variable<String>(parsed.merchant),
        Variable<String>(parsed.note),
        Variable.withString(parsed.occurredAt.toUtc().toIso8601String()),
        Variable.withString(rawInput),
        Variable.withReal(parsed.confidence),
        Variable.withString(now),
        Variable.withInt(id),
      ],
    );
    _changes.add(null);
  }

  Future<void> deleteTransaction(int id) async {
    await _database.customUpdate(
      'DELETE FROM transactions WHERE id = ?',
      variables: [Variable.withInt(id)],
    );
    _changes.add(null);
  }

  Future<void> deleteAllData() async {
    await _database.transaction(() async {
      await _database.customStatement('DELETE FROM transactions');
      await _database.customStatement('DELETE FROM budgets');
      await _database.customStatement('DELETE FROM ai_reports');
    });
    _changes.add(null);
  }

  Future<int> monthlyTotal(DateTime month, {String? currency}) async {
    final start = DateTime.utc(month.year, month.month);
    final end = DateTime.utc(month.year, month.month + 1);
    final row = await _database.customSelect(
      "SELECT COALESCE(SUM(amountMinor), 0) AS total FROM transactions WHERE status = 'saved' AND occurredAt >= ? AND occurredAt < ?${currency == null ? '' : ' AND currency = ?'}",
      variables: [
        Variable.withString(start.toIso8601String()),
        Variable.withString(end.toIso8601String()),
        if (currency != null) Variable.withString(currency),
      ],
    ).getSingle();
    return row.read<int>('total');
  }

  Future<Map<int, int>> dailyTotals(
    DateTime month, {
    String? currency,
  }) async {
    final start = DateTime.utc(month.year, month.month);
    final end = DateTime.utc(month.year, month.month + 1);
    final rows = await _database.customSelect(
      '''
      SELECT CAST(strftime('%d', occurredAt) AS INTEGER) AS day,
             SUM(amountMinor) AS total
      FROM transactions
      WHERE status = 'saved' AND occurredAt >= ? AND occurredAt < ?${currency == null ? '' : ' AND currency = ?'}
      GROUP BY day ORDER BY day
      ''',
      variables: [
        Variable.withString(start.toIso8601String()),
        Variable.withString(end.toIso8601String()),
        if (currency != null) Variable.withString(currency),
      ],
    ).get();
    return {
      for (final row in rows)
        row.read<int>('day'): row.read<int>('total'),
    };
  }

  Future<Map<ExpenseCategory, int>> totalsByCategory(
    DateTime month, {
    String? currency,
  }) async {
    final start = DateTime.utc(month.year, month.month);
    final end = DateTime.utc(month.year, month.month + 1);
    final rows = await _database.customSelect(
      "SELECT categoryId, SUM(amountMinor) AS total FROM transactions WHERE status = 'saved' AND occurredAt >= ? AND occurredAt < ?${currency == null ? '' : ' AND currency = ?'} GROUP BY categoryId",
      variables: [
        Variable.withString(start.toIso8601String()),
        Variable.withString(end.toIso8601String()),
        if (currency != null) Variable.withString(currency),
      ],
    ).get();
    return {
      for (final row in rows)
        if (ExpenseCategory.fromValue(row.read<String>('categoryId'))
            case final category?)
          category: row.read<int>('total'),
    };
  }

  Future<Map<String, Object?>> coachAggregates(
    DateTime month, {
    required String currency,
  }) async {
    final monthStart = DateTime.utc(month.year, month.month);
    final previousStart = DateTime.utc(month.year, month.month - 1);
    final currentTotal = await monthlyTotal(monthStart, currency: currency);
    final previousTotal = await monthlyTotal(previousStart, currency: currency);
    final categoryTotals = await totalsByCategory(
      monthStart,
      currency: currency,
    );
    final merchants = await _database.customSelect(
      '''
      SELECT merchant, SUM(amountMinor) AS total
      FROM transactions
      WHERE status = 'saved' AND currency = ?
        AND merchant IS NOT NULL AND merchant != ''
        AND occurredAt >= ? AND occurredAt < ?
      GROUP BY merchant ORDER BY total DESC LIMIT 5
      ''',
      variables: [
        Variable.withString(currency),
        Variable.withString(monthStart.toIso8601String()),
        Variable.withString(DateTime.utc(month.year, month.month + 1).toIso8601String()),
      ],
    ).get();
    final budgets = await _database.customSelect(
      'SELECT categoryId, limitMinor FROM budgets WHERE monthKey = ?',
      variables: [
        Variable.withString(
          '${month.year.toString().padLeft(4, '0')}-${month.month.toString().padLeft(2, '0')}',
        ),
      ],
    ).get();

    return {
      'month': '${month.year}-${month.month.toString().padLeft(2, '0')}',
      'currency': currency,
      'currentTotalMinor': currentTotal,
      'previousTotalMinor': previousTotal,
      'categoryTotalsMinor': {
        for (final entry in categoryTotals.entries)
          entry.key.name: entry.value,
      },
      'budgetLimitsMinor': [
        for (final row in budgets)
          {
            'category': row.read<String?>('categoryId') ?? 'all',
            'limitMinor': row.read<int>('limitMinor'),
          },
      ],
      'topMerchantsByTotalMinor': [
        for (final row in merchants)
          {
            'merchant': row.read<String>('merchant'),
            'totalMinor': row.read<int>('total'),
          },
      ],
    };
  }

  Future<Map<String, dynamic>?> cachedCoachReport(String monthKey) async {
    final rows = await _database.customSelect(
      'SELECT reportJson FROM ai_reports WHERE monthKey = ?',
      variables: [Variable.withString(monthKey)],
    ).get();
    if (rows.isEmpty) return null;
    final decoded = jsonDecode(rows.first.read<String>('reportJson'));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Cached coach report is malformed.');
    }
    return decoded;
  }

  Future<void> cacheCoachReport(
    String monthKey,
    Map<String, dynamic> report,
  ) async {
    await _database.customStatement(
      'INSERT INTO ai_reports(monthKey, reportJson, createdAt) VALUES (?, ?, ?) ON CONFLICT(monthKey) DO UPDATE SET reportJson = excluded.reportJson, createdAt = excluded.createdAt',
      [
        Variable.withString(monthKey),
        Variable.withString(jsonEncode(report)),
        Variable.withString(DateTime.now().toUtc().toIso8601String()),
      ],
    );
  }

  Future<void> dispose() => _changes.close();

  ExpenseTransaction _mapTransaction(QueryRow row) {
    final data = row.data;
    final category =
        ExpenseCategory.fromValue(data['categoryId'] as String?) ??
        ExpenseCategory.other;
    return ExpenseTransaction(
      id: data['id'] as int,
      amountMinor: data['amountMinor'] as int?,
      currency: data['currency'] as String,
      category: category,
      merchant: data['merchant'] as String?,
      note: data['note'] as String?,
      occurredAt: DateTime.parse(data['occurredAt'] as String).toUtc(),
      source: data['source'] as String,
      receiptImagePath: data['receiptImagePath'] as String?,
      rawInput: data['rawInput'] as String?,
      aiConfidence: (data['aiConfidence'] as num?)?.toDouble(),
      status: data['status'] as String,
      createdAt: DateTime.parse(data['createdAt'] as String).toUtc(),
      updatedAt: DateTime.parse(data['updatedAt'] as String).toUtc(),
    );
  }
}
