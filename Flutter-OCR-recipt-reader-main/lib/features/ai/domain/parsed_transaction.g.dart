// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parsed_transaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ParsedTransaction _$ParsedTransactionFromJson(Map<String, dynamic> json) =>
    _ParsedTransaction(
      amountMinor: (json['amountMinor'] as num).toInt(),
      currency: json['currency'] as String,
      category: $enumDecode(_$ExpenseCategoryEnumMap, json['category']),
      occurredAt: DateTime.parse(json['occurredAt'] as String),
      confidence: (json['confidence'] as num).toDouble(),
      merchant: json['merchant'] as String?,
      note: json['note'] as String?,
    );

Map<String, dynamic> _$ParsedTransactionToJson(_ParsedTransaction instance) =>
    <String, dynamic>{
      'amountMinor': instance.amountMinor,
      'currency': instance.currency,
      'category': _$ExpenseCategoryEnumMap[instance.category]!,
      'occurredAt': instance.occurredAt.toIso8601String(),
      'confidence': instance.confidence,
      'merchant': instance.merchant,
      'note': instance.note,
    };

const _$ExpenseCategoryEnumMap = {
  ExpenseCategory.food: 'food',
  ExpenseCategory.transport: 'transport',
  ExpenseCategory.groceries: 'groceries',
  ExpenseCategory.bills: 'bills',
  ExpenseCategory.health: 'health',
  ExpenseCategory.education: 'education',
  ExpenseCategory.shopping: 'shopping',
  ExpenseCategory.entertainment: 'entertainment',
  ExpenseCategory.other: 'other',
};
