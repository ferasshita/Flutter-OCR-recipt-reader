import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/navigation/route_arguments.dart';
import '../../../generated/l10n/app_localizations.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  final _controller = TextEditingController();
  bool _isParsing = false;
  String? _errorMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _parse() async {
    final input = _controller.text.trim();
    if (input.isEmpty || _isParsing) return;

    setState(() {
      _isParsing = true;
      _errorMessage = null;
    });

    try {
      debugPrint('AI: Getting currency...');

      final currency = await ref
          .read(currentCurrencyProvider.future)
          .timeout(const Duration(seconds: 10));

      debugPrint('AI: Sending request to Gemini...');

      final parsed = await ref
          .read(aiExpenseServiceProvider)
          .parseTextMany(
        input,
        currentDate: DateTime.now(),
        defaultCurrency: currency,
      )
          .timeout(const Duration(seconds: 60));

      debugPrint('AI: Response received successfully');

      if (!mounted) return;

      context.push(
        '/review',
        extra: ReviewArguments(
          parsed: parsed.first,
          remaining: parsed.skip(1).toList(),
          rawInput: input,
        ),
      );
    } on Object catch (error) {
      debugPrint('AI ERROR: $error');

      if (!mounted) return;

      setState(() =>
      _errorMessage = AppLocalizations.of(context).aiUnavailable);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).aiUnavailable),
        ),
      );

      context.push('/review', extra: ReviewArguments(rawInput: input));
    } finally {
      if (mounted) setState(() => _isParsing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.typeSentence)),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 28),
        children: [
          Text(
            l10n.enterSentence,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            minLines: 3,
            maxLines: 6,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _parse(),
            decoration: InputDecoration(
              hintText: l10n.sentenceHint,
              alignLabelWithHint: true,
            ),
          ),
          if (_errorMessage case final message?) ...[
            const SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _isParsing ? null : _parse,
            icon: _isParsing
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.arrow_forward),
            label: Text(_isParsing ? l10n.parsing : l10n.parseExpense),
          ),
          const SizedBox(height: 20),
          const _ExampleExpenses(),
        ],
      ),
    );
  }
}

class _ExampleExpenses extends StatelessWidget {
  const _ExampleExpenses();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Text(l10n.sentenceHint),
      ),
    );
  }
}
