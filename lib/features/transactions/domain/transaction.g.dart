// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExpenseTransaction _$ExpenseTransactionFromJson(Map<String, dynamic> json) =>
    _ExpenseTransaction(
      id: (json['id'] as num).toInt(),
      amountMinor: (json['amountMinor'] as num?)?.toInt(),
      currency: json['currency'] as String,
      category: $enumDecode(_$ExpenseCategoryEnumMap, json['category']),
      occurredAt: DateTime.parse(json['occurredAt'] as String),
      source: json['source'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      merchant: json['merchant'] as String?,
      note: json['note'] as String?,
      receiptImagePath: json['receiptImagePath'] as String?,
      rawInput: json['rawInput'] as String?,
      aiConfidence: (json['aiConfidence'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$ExpenseTransactionToJson(_ExpenseTransaction instance) =>
    <String, dynamic>{
      'id': instance.id,
      'amountMinor': instance.amountMinor,
      'currency': instance.currency,
      'category': _$ExpenseCategoryEnumMap[instance.category]!,
      'occurredAt': instance.occurredAt.toIso8601String(),
      'source': instance.source,
      'status': instance.status,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'merchant': instance.merchant,
      'note': instance.note,
      'receiptImagePath': instance.receiptImagePath,
      'rawInput': instance.rawInput,
      'aiConfidence': instance.aiConfidence,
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
