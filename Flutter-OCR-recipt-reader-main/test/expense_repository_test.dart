import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ai_expense_tracker/data/database/app_database.dart';
import 'package:smart_ai_expense_tracker/data/repositories/expense_repository.dart';
import 'package:smart_ai_expense_tracker/features/ai/domain/parsed_transaction.dart';
import 'package:smart_ai_expense_tracker/features/transactions/domain/expense_category.dart';

void main() {
  late AppDatabase database;
  late ExpenseRepository repository;

  setUp(() {
    database = AppDatabase(executor: NativeDatabase.memory());
    repository = ExpenseRepository(database);
  });

  tearDown(() async {
    await repository.dispose();
    await database.close();
  });

  test('persists transactions and aggregates the current month', () async {
    final now = DateTime.now();
    await repository.saveExpense(
      ParsedTransaction(
        amountMinor: 12500,
        currency: 'LYD',
        category: ExpenseCategory.food,
        occurredAt: now.toUtc(),
        merchant: 'Cafe',
        confidence: 1,
      ),
      source: 'manual',
    );

    expect(await repository.monthlyTotal(now), 12500);
    expect(await repository.totalsByCategory(now), {ExpenseCategory.food: 12500});
    expect((await repository.getTransactions()).single.merchant, 'Cafe');
  });

  test('offline receipt drafts have no fabricated amount', () async {
    final id = await repository.savePendingReceipt(
      receiptImagePath: '/receipt.jpg',
    );
    final draft = (await repository.getPendingTransactions()).single;

    expect(draft.id, id);
    expect(draft.amountMinor, isNull);
    expect(draft.isPending, isTrue);
  });
}
