import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/navigation/route_arguments.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../../core/utils/money.dart';
import '../../../core/config/ai_config.dart';
import '../../../features/ai/domain/parsed_transaction.dart';
import '../../../features/transactions/domain/expense_category.dart';
import '../../../generated/l10n/app_localizations.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({
    required this.parsed,
    this.remaining = const [],
    this.draftId,
    this.imagePath,
    this.rawInput,
    super.key,
  });

  final ParsedTransaction? parsed;
  final List<ParsedTransaction> remaining;
  final int? draftId;
  final String? imagePath;
  final String? rawInput;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _merchantController;
  late final TextEditingController _noteController;
  late final TextEditingController _currencyController;
  late ExpenseCategory _category;
  late DateTime _date;
  bool _saving = false;
  bool _retrying = false;

  bool get _uncertain =>
      (widget.parsed?.confidence ?? 1) < AiConfig.lowConfidenceThreshold;

  @override
  void initState() {
    super.initState();
    final parsed = widget.parsed;
    _amountController = TextEditingController(
      text: parsed == null
          ? ''
          : minorUnitsToInput(parsed.amountMinor, parsed.currency),
    );
    _merchantController = TextEditingController(text: parsed?.merchant ?? '');
    _noteController = TextEditingController(text: parsed?.note ?? '');
    _currencyController = TextEditingController(text: parsed?.currency ?? 'LYD');
    _category = parsed?.category ?? ExpenseCategory.other;
    _date = parsed?.occurredAt.toLocal() ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _merchantController.dispose();
    _noteController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final result = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (result != null) setState(() => _date = result);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final currency = _currencyController.text.trim().toUpperCase();
      final amount = num.parse(
        normalizeArabicDigits(_amountController.text.trim()).replaceAll(',', ''),
      );
      final parsed = ParsedTransaction(
        amountMinor: amountToMinorUnits(amount, currency),
        currency: currency,
        category: _category,
        occurredAt: DateTime(_date.year, _date.month, _date.day).toUtc(),
        merchant: _merchantController.text.trim().isEmpty
            ? null
            : _merchantController.text.trim(),
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
        confidence: widget.parsed?.confidence ?? 1,
      );
      final repository = ref.read(expenseRepositoryProvider);
      if (widget.draftId case final id?) {
        await repository.completePending(
          id,
          parsed,
          rawInput: widget.rawInput ?? '',
        );
      } else {
        await repository.saveExpense(
          parsed,
          source: widget.imagePath != null
              ? 'receipt'
              : widget.rawInput != null
              ? 'text'
              : 'manual',
          rawInput: widget.rawInput,
          receiptImagePath: widget.imagePath,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saved)),
      );
      if (widget.remaining.isNotEmpty) {
        context.pushReplacement(
          '/review',
          extra: ReviewArguments(
            parsed: widget.remaining.first,
            remaining: widget.remaining.skip(1).toList(),
            rawInput: widget.rawInput,
          ),
        );
      } else {
        context.pop();
      }
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).error)),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _discard() async {
    if (widget.draftId case final id?) {
      await ref.read(expenseRepositoryProvider).deleteTransaction(id);
    }
    if (widget.imagePath case final path?) {
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
    if (mounted) context.pop();
  }

  Future<void> _retryReceipt() async {
    final path = widget.imagePath;
    if (path == null) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _retrying = true;
    });
    try {
      final online = await hasNetwork(ref.read(connectivityProvider));
      if (!online) {
        throw StateError('No network is available for receipt retry.');
      }
      final currency = ref.read(currentCurrencyProvider).value ?? 'LYD';
      final parsed = await ref.read(receiptExtractorProvider).extract(
        File(path),
        currentDate: DateTime.now(),
        defaultCurrency: currency,
      );
      if (!mounted) return;
      setState(() {
        _amountController.text =
            minorUnitsToInput(parsed.amountMinor, parsed.currency);
        _currencyController.text = parsed.currency;
        _merchantController.text = parsed.merchant ?? '';
        _noteController.text = parsed.note ?? '';
        _category = parsed.category;
        _date = parsed.occurredAt.toLocal();
      });
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.aiUnavailable)),
        );
      }
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reviewExpense)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 28),
          children: [
            if (widget.imagePath case final path? when File(path).existsSync())
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.file(
                  File(path),
                  height: 190,
                  fit: BoxFit.cover,
                  semanticLabel: l10n.scanReceipt,
                ),
              ),
            const SizedBox(height: 8),
            Text(l10n.reviewHint),
            if (_uncertain) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Theme.of(context).colorScheme.tertiary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l10n.lowConfidence)),
                ],
              ),
            ],
            const SizedBox(height: 18),
            if (widget.draftId != null && widget.imagePath != null) ...[
              OutlinedButton.icon(
                onPressed: _retrying ? null : _retryReceipt,
                icon: _retrying
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh),
                label: Text(_retrying ? l10n.parsing : l10n.retry),
              ),
              const SizedBox(height: 12),
            ],
            _field(
              controller: _amountController,
              label: l10n.amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                final number = num.tryParse(
                  normalizeArabicDigits(value ?? '').replaceAll(',', ''),
                );
                return number == null || number <= 0
                    ? l10n.manualAmountRequired
                    : null;
              },
            ),
            const SizedBox(height: 12),
            _field(
              controller: _currencyController,
              label: l10n.currency,
              textCapitalization: TextCapitalization.characters,
              validator: (value) => value == null || value.trim().length != 3
                  ? l10n.currency
                  : null,
            ),
            const SizedBox(height: 20),
            Text(l10n.category, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final category in ExpenseCategory.values)
                  ChoiceChip(
                    label: Text(_categoryLabel(l10n, category)),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _chooseDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('${l10n.date}: ${MaterialLocalizations.of(context).formatMediumDate(_date)}'),
            ),
            const SizedBox(height: 12),
            _field(controller: _merchantController, label: l10n.merchant),
            const SizedBox(height: 12),
            _field(
              controller: _noteController,
              label: l10n.note,
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.save),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _saving ? null : _discard,
              child: Text(l10n.discard),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      validator: validator,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        filled: _uncertain,
        fillColor: _uncertain
            ? Theme.of(context).colorScheme.tertiaryContainer
            : null,
        suffixIcon: _uncertain
        ? Icon(
            Icons.info_outline,
            semanticLabel: AppLocalizations.of(context).uncertain,
          )
            : null,
      ),
    );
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
