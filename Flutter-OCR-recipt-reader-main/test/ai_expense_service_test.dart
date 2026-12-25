import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_ai_expense_tracker/features/ai/data/ai_expense_service.dart';
import 'package:smart_ai_expense_tracker/features/transactions/domain/expense_category.dart';

class _MockAiClient extends Mock implements AiModelClient {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _MockAiClient client;

  setUp(() {
    client = _MockAiClient();
  });

  test('validates AI transaction fields and LYD precision', () {
    final parsed = validateParsedTransaction(
      {
        'amount': 12.345,
        'currency': 'LYD',
        'category': 'food',
        'date': '2026-12-16T12:00:00Z',
        'merchant': 'مطعم',
        'note': null,
        'confidence': 0.9,
      },
      'LYD',
      now: DateTime(2026, 12, 17),
    );

    expect(parsed.amountMinor, 12345);
    expect(parsed.category, ExpenseCategory.food);
    expect(parsed.merchant, 'مطعم');
  });

  test('rejects unknown categories and far-future dates', () {
    final invalid = {
      'amount': 10,
      'currency': 'LYD',
      'category': 'unknown',
      'date': '2035-01-01T12:00:00Z',
      'confidence': 0.8,
    };
    expect(
      () => validateParsedTransaction(
        invalid,
        'LYD',
        now: DateTime(2026, 12, 17),
      ),
      throwsFormatException,
    );
  });

  test('parses multiple Arabic and English expenses with a mocked model', () async {
    final results = [
      {
        'amount': 20,
        'currency': 'LYD',
        'category': 'food',
        'date': '2026-12-17T00:00:00Z',
        'merchant': null,
        'note': 'غداء',
        'confidence': 0.92,
      },
      {
        'amount': 35,
        'currency': 'LYD',
        'category': 'transport',
        'date': '2026-12-16T00:00:00Z',
        'merchant': null,
        'note': 'fuel',
        'confidence': 0.88,
      },
    ];
    when(() => client.generateText(any())).thenAnswer((invocation) async {
      final prompt = invocation.positionalArguments.single as String;
      expect(prompt, contains('Current device date:'));
      expect(prompt, contains('20'));
      return jsonEncode(results);
    });

    final service = AiExpenseService(client);
    final parsed = await service.parseTextMany(
      'أنفقت ٢٠ ديناراً على الغداء and spent 35 LYD on fuel yesterday',
      currentDate: DateTime(2026, 12, 17),
      defaultCurrency: 'LYD',
    );

    expect(parsed, hasLength(2));
    expect(parsed.first.amountMinor, 20000);
    expect(parsed.last.category, ExpenseCategory.transport);
  });
}
