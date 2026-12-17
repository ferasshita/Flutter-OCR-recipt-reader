import 'dart:io';
import 'dart:async';

import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/app_preferences.dart';
import '../../../core/providers.dart';
import '../../../generated/l10n/app_localizations.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final theme = ref.watch(themeModeProvider);
    final currency = ref.watch(currentCurrencyProvider).value ?? 'LYD';
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(l10n.language),
                  trailing: DropdownButton<Locale>(
                    value: locale.languageCode == 'ar'
                        ? const Locale('ar')
                        : const Locale('en'),
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(
                        value: const Locale('en'),
                        child: Text(l10n.english),
                      ),
                      DropdownMenuItem(
                        value: const Locale('ar'),
                        child: Text(l10n.arabic),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        unawaited(
                          ref.read(localeProvider.notifier).setLocale(value),
                        );
                      }
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.payments_outlined),
                  title: Text(l10n.currency),
                  trailing: DropdownButton<String>(
                    value: currency,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 'LYD', child: Text('LYD')),
                      DropdownMenuItem(value: 'USD', child: Text('USD')),
                      DropdownMenuItem(value: 'EUR', child: Text('EUR')),
                      DropdownMenuItem(value: 'GBP', child: Text('GBP')),
                    ],
                    onChanged: (value) async {
                      if (value == null) return;
                      await ref
                          .read(settingsRepositoryProvider)
                          .setValue('currency', value);
                      ref.invalidate(currentCurrencyProvider);
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: Text(l10n.theme),
                  trailing: DropdownButton<ThemeMode>(
                    value: theme,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(
                        value: ThemeMode.system,
                        child: Text(l10n.systemTheme),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.light,
                        child: Text(l10n.lightTheme),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.dark,
                        child: Text(l10n.darkTheme),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        unawaited(
                          ref.read(themeModeProvider.notifier).setTheme(value),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.ios_share),
                  title: Text(l10n.exportCsv),
                  onTap: () => _export(context, ref),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.delete_forever_outlined,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(l10n.deleteAllData),
                  onTap: () => _deleteAll(context, ref),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    try {
      final items = await ref.read(expenseRepositoryProvider).getTransactions();
      final saved = items.where((item) => !item.isPending).toList();
      if (saved.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.noDataToExport)),
          );
        }
        return;
      }
      final rows = <List<Object?>>[
        [
          l10n.date,
          l10n.amount,
          l10n.currency,
          l10n.category,
          l10n.merchant,
          l10n.note,
          l10n.source,
        ],
        for (final item in saved)
          [
            item.occurredAt.toUtc().toIso8601String(),
            item.amountMinor,
            item.currency,
            _safeCsvCell(item.category.name),
            _safeCsvCell(item.merchant ?? ''),
            _safeCsvCell(item.note ?? ''),
            _safeCsvCell(item.source),
          ],
      ];
      final csv = const ListToCsvConverter().convert(rows);
      final temporaryDirectory = await getTemporaryDirectory();
      final file = File('${temporaryDirectory.path}/smart-expenses.csv');
      await file.writeAsString(csv, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'text/csv')],
          text: l10n.exportCsv,
        ),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.exportReady)),
        );
      }
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.error)),
        );
      }
    }
  }

  String _safeCsvCell(String value) =>
      RegExp(r'^\s*[=+\-@]').hasMatch(value) ? "'$value" : value;

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteAllData),
        content: Text(l10n.deleteAllConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(expenseRepositoryProvider).deleteAllData();
      final support = await getApplicationSupportDirectory();
      final receipts = Directory('${support.path}/receipts');
      if (await receipts.exists()) await receipts.delete(recursive: true);
      ref.invalidate(transactionsProvider);
      ref.invalidate(monthlyTotalProvider);
      ref.invalidate(monthlyBudgetLimitProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.dataDeleted)),
        );
      }
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.error)),
        );
      }
    }
  }
}
