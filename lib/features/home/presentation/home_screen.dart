import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/providers.dart';
import '../../../core/navigation/route_arguments.dart';
import '../../../core/utils/money.dart';
import '../../../features/transactions/domain/expense_category.dart';
import '../../../features/transactions/domain/transaction.dart';
import '../../../generated/l10n/app_localizations.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final transactions = ref.watch(transactionsProvider);
    final total = ref.watch(monthlyTotalProvider);
    final budget = ref.watch(monthlyBudgetLimitProvider);
    final currency = ref.watch(currentCurrencyProvider).value ?? 'LYD';
    final locale = Localizations.localeOf(context).toString();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            tooltip: l10n.settings,
            onPressed: () => context.go('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(transactionsProvider);
          ref.invalidate(monthlyTotalProvider);
        },
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 120),
          children: [
            Text(
              l10n.thisMonth,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      total.when(
                        data: (amount) => formatMinorUnits(
                          amount,
                          currency,
                          locale: locale,
                        ),
                        error: (_, _) => '—',
                        loading: () => '…',
                      ),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      budget.when(
                        data: (limit) => limit == 0
                            ? l10n.monthlyBudget
                            : l10n.budgetProgress(
                                formatMinorUnits(
                                  total.value ?? 0,
                                  currency,
                                  locale: locale,
                                ),
                                formatMinorUnits(
                                  limit,
                                  currency,
                                  locale: locale,
                                ),
                              ),
                        error: (_, _) => l10n.monthlyBudget,
                        loading: () => l10n.monthlyBudget,
                      ),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: budget.value == null || budget.value == 0
                          ? 0
                          : ((total.value ?? 0) / budget.value!)
                                .clamp(0, 1)
                                .toDouble(),
                      minHeight: 8,
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.recentTransactions,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/transactions'),
                  child: Text(l10n.seeAll),
                ),
              ],
            ),
            const SizedBox(height: 12),
            transactions.when(
              data: (items) {
                final saved = items.where((item) => !item.isPending).take(5).toList();
                if (saved.isEmpty) return _EmptyTransactions(l10n: l10n);
                return Column(
                  children: [
                    for (final item in saved)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _TransactionTile(
                          item: item,
                          currency: currency,
                          locale: locale,
                          dateLocale: Localizations.localeOf(context).toString(),
                        ),
                      ),
                  ],
                );
              },
              error: (_, _) => Text(l10n.error),
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(36),
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            transactions.whenOrNull(
                  data: (items) {
                    final pending =
                        items.where((item) => item.isPending).toList();
                    if (pending.isEmpty) return const SizedBox.shrink();
                    return Card(
                      child: Column(
                        children: [
                          for (final item in pending)
                            ListTile(
                              leading: const Icon(Icons.cloud_off_outlined),
                              title: Text(l10n.pendingReceipt),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => context.push(
                                '/review',
                                extra: ReviewArguments(
                                  draftId: item.id,
                                  imagePath: item.receiptImagePath,
                                  rawInput: item.rawInput,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ) ??
                const SizedBox.shrink(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddOptions(context),
        icon: const Icon(Icons.add),
        label: Text(l10n.addExpense),
      ),
    );
  }

  void _showAddOptions(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _AddOption(
                icon: Icons.document_scanner_outlined,
                label: l10n.scanReceipt,
                onTap: () {
                  Navigator.pop(context);
                  context.push('/scan');
                },
              ),
              _AddOption(
                icon: Icons.chat_bubble_outline,
                label: l10n.typeSentence,
                onTap: () {
                  Navigator.pop(context);
                  context.push('/add-text');
                },
              ),
              _AddOption(
                icon: Icons.edit_note_outlined,
                label: l10n.manualEntry,
                onTap: () {
                  Navigator.pop(context);
                  context.push('/review');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddOption extends StatelessWidget {
  const _AddOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    minTileHeight: 56,
    leading: Icon(icon),
    title: Text(label),
    onTap: onTap,
  );
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 44,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(l10n.noTransactions),
          const SizedBox(height: 4),
          Text(
            l10n.startTracking,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    ),
  );
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.item,
    required this.currency,
    required this.locale,
    required this.dateLocale,
  });

  final ExpenseTransaction item;
  final String currency;
  final String locale;
  final String dateLocale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categoryName = switch (item.category) {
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
    return Card(
      child: ListTile(
        minTileHeight: 64,
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: const Icon(Icons.receipt_long_outlined),
        ),
        title: Text(item.merchant?.trim().isNotEmpty == true
            ? item.merchant!
            : categoryName),
        subtitle: Text(
          '$categoryName · ${DateFormat.yMMMd(dateLocale).format(item.occurredAt.toLocal())}',
        ),
        trailing: Text(
          formatMinorUnits(
            item.amountMinor ?? 0,
            item.currency.isEmpty ? currency : item.currency,
            locale: locale,
          ),
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
