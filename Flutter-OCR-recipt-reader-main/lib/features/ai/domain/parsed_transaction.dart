import 'package:freezed_annotation/freezed_annotation.dart';

import '../../transactions/domain/expense_category.dart';

part 'parsed_transaction.freezed.dart';
part 'parsed_transaction.g.dart';

/// A validated expense suggestion returned by the AI pipeline.
@freezed
abstract class ParsedTransaction with _$ParsedTransaction {
  const factory ParsedTransaction({
    required int amountMinor,
    required String currency,
    required ExpenseCategory category,
    required DateTime occurredAt,
    required double confidence,
    String? merchant,
    String? note,
  }) = _ParsedTransaction;

  factory ParsedTransaction.fromJson(Map<String, dynamic> json) =>
      _$ParsedTransactionFromJson(json);
}
