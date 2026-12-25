import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/services.dart';

import '../../../core/config/ai_config.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../../core/utils/money.dart';
import '../../transactions/domain/expense_category.dart';
import '../domain/parsed_transaction.dart';

/// Mockable boundary for AI text and image generation.
abstract interface class AiModelClient {
  Future<String> generateText(String prompt);
  Future<String> generateReceiptText(String prompt);
  Future<String> generateImage(String prompt, Uint8List imageBytes);
}

/// Firebase AI Logic adapter with a strict JSON response schema.
class FirebaseAiModelClient implements AiModelClient {
  FirebaseAiModelClient()
    : _textModel = FirebaseAI.googleAI().generativeModel(
        model: AiConfig.modelName,
        generationConfig: GenerationConfig(
          temperature: 0.1,
          responseMimeType: 'application/json',
          responseSchema: Schema.array(items: _transactionSchema),
        ),
      ),
      _receiptModel = FirebaseAI.googleAI().generativeModel(
        model: AiConfig.modelName,
        generationConfig: GenerationConfig(
          temperature: 0.1,
          responseMimeType: 'application/json',
          responseSchema: _transactionSchema,
        ),
      );

  final GenerativeModel _textModel;
  final GenerativeModel _receiptModel;

  static final _transactionSchema = Schema.object(
    properties: {
      'amount': Schema.number(),
      'currency': Schema.string(),
      'category': Schema.enumString(
        enumValues: ExpenseCategory.values.map((value) => value.name).toList(),
      ),
      'date': Schema.string(),
      'merchant': Schema.string(nullable: true),
      'note': Schema.string(nullable: true),
      'confidence': Schema.number(),
    },
    optionalProperties: ['merchant', 'note'],
  );

  @override
  Future<String> generateText(String prompt) async {
    final response = await _textModel.generateContent([Content.text(prompt)]);
    final text = response.text;
    if (text == null || text.trim().isEmpty) {
      throw const FormatException('The AI model returned an empty response.');
    }
    return text;
  }

  @override
  Future<String> generateImage(String prompt, Uint8List imageBytes) async {
    final response = await _receiptModel.generateContent([
      Content.multi([
        TextPart(prompt),
        InlineDataPart('image/jpeg', imageBytes),
      ]),
    ]);
    final text = response.text;
    if (text == null || text.trim().isEmpty) {
      throw const FormatException('The AI model returned an empty response.');
    }
    return text;
  }

  @override
  Future<String> generateReceiptText(String prompt) async {
    final response = await _receiptModel.generateContent([Content.text(prompt)]);
    final text = response.text;
    if (text == null || text.trim().isEmpty) {
      throw const FormatException('The AI model returned an empty response.');
    }
    return text;
  }
}

/// Parses and validates a single expense suggestion.
class AiExpenseService {
  const AiExpenseService(this._client);
  final AiModelClient _client;

  Future<ParsedTransaction> parseText(
    String input, {
    required DateTime currentDate,
    required String defaultCurrency,
  }) async {
    final parsed = await parseTextMany(
      input,
      currentDate: currentDate,
      defaultCurrency: defaultCurrency,
    );
    return parsed.first;
  }

  Future<List<ParsedTransaction>> parseTextMany(
    String input, {
    required DateTime currentDate,
    required String defaultCurrency,
  }) async {
    final systemPrompt = await rootBundle.loadString(
      'lib/features/ai/prompts/expense_parser.txt',
    );
    final prompt = '''
$systemPrompt
Expense sentence: ${normalizeArabicDigits(input)}
Current device date: ${_localDateOnly(currentDate)}
Default currency: $defaultCurrency
''';
    return _retryMany(() => _client.generateText(prompt), defaultCurrency);
  }

  Future<ParsedTransaction> parseReceipt(
    Uint8List bytes, {
    required DateTime currentDate,
    required String defaultCurrency,
    String? ocrText,
    bool useImage = true,
  }) async {
    final systemPrompt = await rootBundle.loadString(
      'lib/features/ai/prompts/receipt_parser.txt',
    );
    final prompt = '''
$systemPrompt
Current device date: ${_localDateOnly(currentDate)}
Default currency: $defaultCurrency
${ocrText == null ? '' : 'Receipt OCR text: ${normalizeArabicDigits(ocrText)}'}
''';
    return _retrySingle(
      () => useImage
          ? _client.generateImage(prompt, bytes)
          : _client.generateReceiptText(prompt),
      defaultCurrency,
    );
  }

  Future<List<ParsedTransaction>> _retryMany(
    Future<String> Function() generate,
    String defaultCurrency,
  ) async {
    Object? lastError;
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final response = jsonDecode(await generate());
        if (response is! List || response.isEmpty) {
          throw const FormatException('Expected a non-empty list from AI.');
        }

        return [
          for (final item in response)
            if (item is Map<String, dynamic>)
              validateParsedTransaction(item, defaultCurrency)
            else
              throw const FormatException('Expected expense objects from AI.'),
        ];
      } on FormatException catch (error) {
        lastError = error;
      } on TypeError catch (error) {
        lastError = error;
      }
    }
    throw FormatException('AI response could not be validated: $lastError');
  }

  Future<ParsedTransaction> _retrySingle(
    Future<String> Function() generate,
    String defaultCurrency,
  ) async {
    Object? lastError;
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final response = jsonDecode(await generate());
        if (response is! Map<String, dynamic>) {
          throw const FormatException('Expected an expense object from AI.');
        }
        return validateParsedTransaction(response, defaultCurrency);
      } on FormatException catch (error) {
        lastError = error;
      } on TypeError catch (error) {
        lastError = error;
      }
    }
    throw FormatException('AI response could not be validated: $lastError');
  }

  String _localDateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day).toIso8601String();
}

/// Validates the schema fields and converts the amount to integer minor units.
ParsedTransaction validateParsedTransaction(
  Map<String, dynamic> json,
  String defaultCurrency, {
  DateTime? now,
}) {
  final rawAmount = json['amount'];
  final amount = rawAmount is num ? rawAmount : null;
  final rawCurrency = json['currency'];
  final currency = rawCurrency is String
      ? rawCurrency.toUpperCase()
      : defaultCurrency;
  final category = ExpenseCategory.fromValue(json['category'] as String?);
  final dateValue = json['date'];
  final date = dateValue is String ? DateTime.tryParse(dateValue) : null;
  final confidence = json['confidence'];

  if (amount == null ||
      !amount.isFinite ||
      amount <= 0 ||
      !RegExp(r'^[A-Z]{3}$').hasMatch(currency) ||
      category == null ||
      date == null ||
      confidence is! num ||
      !confidence.isFinite ||
      confidence < 0 ||
      confidence > 1) {
    throw const FormatException('AI expense fields are incomplete or invalid.');
  }
  final reference = now ?? DateTime.now();
  if (date.isAfter(reference.add(const Duration(days: 1)))) {
    throw const FormatException('AI expense date is too far in the future.');
  }
  final merchant = json['merchant'];
  final note = json['note'];
  if (merchant != null && merchant is! String || note != null && note is! String) {
    throw const FormatException('AI merchant and note must be text or null.');
  }

  return ParsedTransaction(
    amountMinor: amountToMinorUnits(amount, currency),
    currency: currency,
    category: category,
    occurredAt: date.toUtc(),
    merchant: merchant as String?,
    note: note as String?,
    confidence: confidence.toDouble(),
  );
}
