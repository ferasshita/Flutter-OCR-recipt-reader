import 'dart:io';
import 'dart:async';

import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../data/database/app_database.dart';
import '../data/repositories/expense_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../features/ai/data/ai_expense_service.dart';
import '../features/ai/data/ai_coach_service.dart';
import '../features/ai/data/receipt_extractor.dart';
import '../features/transactions/domain/transaction.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(() => unawaited(database.close()));
  return database;
});

final firebaseReadyProvider = Provider<bool>((ref) => false);

final expenseRepositoryProvider = Provider<ExpenseRepository>(
  (ref) {
    final repository = ExpenseRepository(ref.watch(databaseProvider));
    ref.onDispose(() => unawaited(repository.dispose()));
    return repository;
  },
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

final transactionsProvider = StreamProvider<List<ExpenseTransaction>>(
  (ref) => ref.watch(expenseRepositoryProvider).watchTransactions(),
);

final monthlyTotalProvider = FutureProvider<int>((ref) async {
  ref.watch(transactionsProvider);
  final repository = ref.watch(expenseRepositoryProvider);
  final currency = await ref.watch(currentCurrencyProvider.future);
  return repository.monthlyTotal(DateTime.now(), currency: currency);
});

final monthlyBudgetLimitProvider = FutureProvider<int>((ref) async {
  final now = DateTime.now();
  final monthKey =
      '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}';
  final budgets = await ref
      .watch(settingsRepositoryProvider)
      .getBudgets(monthKey);
  for (final budget in budgets) {
    if (budget['categoryId'] == 'all') return budget['limitMinor']! as int;
  }
  return 0;
});

final aiExpenseServiceProvider = Provider<AiExpenseService>(
  (ref) {
    if (!ref.watch(firebaseReadyProvider)) {
      throw StateError(
        'Configure Firebase for this Android app to use Firebase AI Logic.',
      );
    }
    return AiExpenseService(FirebaseAiModelClient());
  },
);

final aiCoachServiceProvider = Provider<AiCoachService>(
  (ref) {
    if (!ref.watch(firebaseReadyProvider)) {
      throw StateError(
        'Configure Firebase for this Android app to use Firebase AI Logic.',
      );
    }
    return AiCoachService();
  },
);

final receiptExtractorProvider = Provider<ReceiptExtractor>(
  (ref) => ReceiptExtractor(ref.watch(aiExpenseServiceProvider)),
);

final connectivityProvider = Provider<Connectivity>((ref) => Connectivity());

final currentCurrencyProvider = FutureProvider<String>(
  (ref) => ref
      .watch(settingsRepositoryProvider)
      .getValue('currency', fallback: 'LYD'),
);

final pendingReceiptsProvider = FutureProvider<List<ExpenseTransaction>>(
  (ref) => ref.watch(expenseRepositoryProvider).getPendingTransactions(),
);

Future<bool> hasNetwork(Connectivity connectivity) async {
  final results = await connectivity.checkConnectivity();
  return results.any((result) => result != ConnectivityResult.none);
}

Future<File> persistReceiptImage(File original) async {
  final supportDirectory = await getApplicationSupportDirectory();
  final directory = Directory('${supportDirectory.path}/receipts');
  await directory.create(recursive: true);
  final decoded = img.decodeImage(await original.readAsBytes());
  if (decoded == null) {
    throw const FormatException('Unsupported or unreadable receipt image.');
  }
  final sanitized = img.encodeJpg(decoded, quality: 90);
  final target = File(
    '${directory.path}/${DateTime.now().microsecondsSinceEpoch}.jpg',
  );
  return target.writeAsBytes(sanitized, flush: true);
}
