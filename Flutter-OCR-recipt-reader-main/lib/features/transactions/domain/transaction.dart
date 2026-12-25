import 'package:freezed_annotation/freezed_annotation.dart';

import 'expense_category.dart';

part 'transaction.freezed.dart';
part 'transaction.g.dart';

/// A persisted or pending expense transaction.
@freezed
abstract class ExpenseTransaction with _$ExpenseTransaction {
  const factory ExpenseTransaction({
    required int id,
    required int? amountMinor,
    required String currency,
    required ExpenseCategory category,
    required DateTime occurredAt,
    required String source,
    required String status,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? merchant,
    String? note,
    String? receiptImagePath,
    String? rawInput,
    double? aiConfidence,
  }) = _ExpenseTransaction;

  factory ExpenseTransaction.fromJson(Map<String, dynamic> json) =>
      _$ExpenseTransactionFromJson(json);

  const ExpenseTransaction._();

  bool get isPending => status == 'pending';
}
