import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../../core/utils/money.dart';
import '../../../features/transactions/domain/expense_category.dart';
import '../../../generated/l10n/app_localizations.dart';

class BudgetsScreen extends ConsumerStatefulWidget {
  const BudgetsScreen({super.key});

  @override
  ConsumerState<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends ConsumerState<BudgetsScreen> {
  final _budgetController = TextEditingController();
  ExpenseCategory? _category;
  bool _saving = false;

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  String get _monthKey {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currency = ref.watch(currentCurrencyProvider).value ?? 'LYD';
    final locale = Localizations.localeOf(context).toString();
    final budgets = ref.watch(budgetsProvider(_monthKey));
    final categorySpending =
        ref.watch(categorySpendingProvider).value ?? const {};
    return Scaffold(
      appBar: AppBar(title: Text(l10n.budgets)),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 28),
        children: [
          Text(
            DateFormat.yMMMM(Localizations.localeOf(context).toString())
                .format(DateTime.now()),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          budgets.when(
            data: (items) {
              if (items.isEmpty) return Text(l10n.noBudgets);
              return Column(
                children: [
                  for (final item in items)
                    _BudgetCard(
                      item: item,
                      categorySpending: categorySpending,
                      currency: currency,
                      locale: locale,
                    ),
                ],
              );
            },
            error: (_, _) => Text(l10n.error),
            loading: () => const LinearProgressIndicator(),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.setBudget, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<ExpenseCategory?>(
                    value: _category,
                    decoration: InputDecoration(labelText: l10n.category),
                    items: [
                      DropdownMenuItem<ExpenseCategory?>(
                        value: null,
                        child: Text(l10n.overallBudget),
                      ),
                      for (final category in ExpenseCategory.values)
                        DropdownMenuItem<ExpenseCategory?>(
                          value: category,
                          child: Text(_categoryLabel(l10n, category)),
                        ),
                    ],
                    onChanged: (value) => setState(() => _category = value),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _budgetController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: '${l10n.budgetLimit} ($currency)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saving ? null : _saveBudget,
                      child: Text(l10n.save),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveBudget() async {
    final l10n = AppLocalizations.of(context);
    final amount = num.tryParse(
      normalizeArabicDigits(_budgetController.text.trim()).replaceAll(',', ''),
    );
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.manualAmountRequired)),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final currency = ref.read(currentCurrencyProvider).value ?? 'LYD';
      await ref.read(settingsRepositoryProvider).setBudget(
        _category?.name ?? 'all',
        _monthKey,
        amountToMinorUnits(amount, currency),
      );
      ref.invalidate(budgetsProvider(_monthKey));
      ref.invalidate(monthlyBudgetLimitProvider);
      _budgetController.clear();
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.error)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _categoryLabel(AppLocalizations l10n, ExpenseCategory category) =>
      switch (category) {
        ExpenseCategory.food => l10n.food,
        ExpenseCategory.transport => l10n.transport,
        ExpenseCategory.groceries => l10n.groceries,
        ExpenseCategory.bills => l10n.bills,
        ExpenseCategory.health => l10n.health,
        ExpenseCategory.education => l10n.education,
        ExpenseCategory.shopping => l10n.shopping,
        ExpenseCategory.entertainment => l10n.entertainment,
        ExpenseCategory.other => l10n.other,
      };
}

final budgetsProvider =
    FutureProvider.family<List<Map<String, Object?>>, String>((ref, monthKey) {
      return ref.read(settingsRepositoryProvider).getBudgets(monthKey);
    });

final categorySpendingProvider =
    FutureProvider<Map<ExpenseCategory, int>>((ref) async {
      ref.watch(transactionsProvider);
      final repository = ref.watch(expenseRepositoryProvider);
      final currency = await ref.watch(currentCurrencyProvider.future);
      return repository.totalsByCategory(DateTime.now(), currency: currency);
    });

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({
    required this.item,
    required this.categorySpending,
    required this.currency,
    required this.locale,
  });

  final Map<String, Object?> item;
  final Map<ExpenseCategory, int> categorySpending;
  final String currency;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final limit = item['limitMinor'] as int;
    final category = item['categoryId'] as String?;
    final categoryLabel = category == null || category == 'all'
        ? l10n.overallBudget
        : switch (category) {
            'food' => l10n.food,
            'transport' => l10n.transport,
            'groceries' => l10n.groceries,
            'bills' => l10n.bills,
            'health' => l10n.health,
            'education' => l10n.education,
            'shopping' => l10n.shopping,
            'entertainment' => l10n.entertainment,
            _ => l10n.other,
          };
    final selectedCategory = ExpenseCategory.fromValue(category);
    final spent = category == null || category == 'all'
        ? categorySpending.values.fold<int>(0, (sum, amount) => sum + amount)
        : selectedCategory == null
        ? 0
        : categorySpending[selectedCategory] ?? 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(categoryLabel)),
                  Text(
                    formatMinorUnits(limit, currency, locale: locale),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: (spent / limit).clamp(0, 1).toDouble(),
                minHeight: 8,
                borderRadius: const BorderRadius.all(Radius.circular(10)),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.budgetProgress(
                  formatMinorUnits(spent, currency, locale: locale),
                  formatMinorUnits(limit, currency, locale: locale),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
