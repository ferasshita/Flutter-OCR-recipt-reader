import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers.dart';
import '../../../core/utils/money.dart';
import '../../../features/ai/domain/parsed_transaction.dart';
import '../domain/expense_category.dart';
import '../domain/transaction.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../../main.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() =>
      _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _searchController = TextEditingController();
  ExpenseCategory? _category;
  DateTimeRange? _dateRange;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final transactions = ref.watch(transactionsProvider);
    final currency = ref.watch(currentCurrencyProvider).value ?? 'LYD';
    final locale = Localizations.localeOf(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.transactions)),
      body: transactions.when(
        data: (items) {
          final filtered = items.where((item) {
            final query = _searchController.text.trim().toLowerCase();
            final matchesSearch =
                query.isEmpty ||
                (item.merchant?.toLowerCase().contains(query) ?? false) ||
                (item.note?.toLowerCase().contains(query) ?? false) ||
                (item.rawInput?.toLowerCase().contains(query) ?? false);
            final itemDate = item.occurredAt.toLocal();
            final matchesDate = _dateRange == null ||
                (!itemDate.isBefore(_dateRange!.start) &&
                    !itemDate.isAfter(
                      DateTime(
                        _dateRange!.end.year,
                        _dateRange!.end.month,
                        _dateRange!.end.day,
                        23,
                        59,
                        59,
                      ),
                    ));
            return matchesSearch &&
                matchesDate &&
                (_category == null || item.category == _category);
          }).toList();
          final grouped = <String, List<ExpenseTransaction>>{};
          for (final item in filtered) {
            final day = DateFormat.yMMMMd(locale.toString())
                .format(item.occurredAt.toLocal());
            grouped.putIfAbsent(day, () => []).add(item);
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: l10n.search,
                  ),
                ),
              ),
              SizedBox(
                height: 54,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ActionChip(
                        avatar: const Icon(Icons.date_range, size: 18),
                        label: Text(
                          _dateRange == null
                              ? l10n.dateFilter
                              : '${DateFormat.Md(locale.toString()).format(_dateRange!.start)} – ${DateFormat.Md(locale.toString()).format(_dateRange!.end)}',
                        ),
                        onPressed: _chooseDateRange,
                      ),
                    ),
                    if (_dateRange != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ActionChip(
                          label: Text(l10n.clearDateFilter),
                          onPressed: () => setState(() => _dateRange = null),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(l10n.allCategories),
                        selected: _category == null,
                        onSelected: (_) => setState(() => _category = null),
                      ),
                    ),
                    for (final category in ExpenseCategory.values)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(_categoryLabel(l10n, category)),
                          selected: _category == category,
                          onSelected: (_) => setState(() => _category = category),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          items.isEmpty ? l10n.noTransactions : l10n.search,
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          16,
                          8,
                          16,
                          24,
                        ),
                        children: [
                          for (final entry in grouped.entries) ...[
                            Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                4,
                                12,
                                4,
                                8,
                              ),
                              child: Text(
                                entry.key,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ),
                            for (final item in entry.value)
                              _TransactionRow(
                                item: item,
                                currency: currency,
                                locale: locale.toString(),
                              ),
                          ],
                        ],
                      ),
              ),
            ],
          );
        },
        error: (_, _) => Center(child: Text(l10n.error)),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Future<void> _chooseDateRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDateRange: _dateRange,
    );
    if (range != null) setState(() => _dateRange = range);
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

class _TransactionRow extends ConsumerWidget {
  const _TransactionRow({
    required this.item,
    required this.currency,
    required this.locale,
  });

  final ExpenseTransaction item;
  final String currency;
  final String locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final category = switch (item.category) {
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
    final title = item.merchant?.trim().isNotEmpty == true
        ? item.merchant!
        : category;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Dismissible(
        key: ValueKey(item.id),
        direction: DismissDirection.endToStart,
        background: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.error,
            borderRadius: BorderRadius.circular(24),
          ),
          alignment: AlignmentDirectional.centerEnd,
          padding: const EdgeInsetsDirectional.only(end: 24),
          child: Icon(
            Icons.delete_outline,
            color: Theme.of(context).colorScheme.onError,
          ),
        ),
        onDismissed: (_) async {
          await ref.read(expenseRepositoryProvider).deleteTransaction(item.id);
          if (item.isPending || !context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.delete),
              action: SnackBarAction(
                label: l10n.undo,
                onPressed: () async {
                  final parsed = ParsedTransaction(
                    amountMinor: item.amountMinor!,
                    currency: item.currency,
                    category: item.category,
                    occurredAt: item.occurredAt,
                    merchant: item.merchant,
                    note: item.note,
                    confidence: item.aiConfidence ?? 1,
                  );
                  await ref.read(expenseRepositoryProvider).saveExpense(
                    parsed,
                    source: item.source,
                    rawInput: item.rawInput,
                    receiptImagePath: item.receiptImagePath,
                  );
                },
              ),
            ),
          );
        },
        child: Card(
          child: ListTile(
            minTileHeight: 64,
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                item.isPending ? Icons.cloud_off_outlined : Icons.receipt_long,
              ),
            ),
            title: Text(item.isPending ? l10n.pendingReceipt : title),
            subtitle: Text(
              item.isPending
                  ? l10n.manualEntry
                  : '$category · ${DateFormat.Hm(locale).format(item.occurredAt.toLocal())}',
            ),
            trailing: item.amountMinor == null
                ? null
                : Text(
                    formatMinorUnits(
                      item.amountMinor!,
                      item.currency.isEmpty ? currency : item.currency,
                      locale: locale,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
