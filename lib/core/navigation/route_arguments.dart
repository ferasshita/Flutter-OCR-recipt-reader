import '../../features/ai/domain/parsed_transaction.dart';

class ReviewArguments {
  const ReviewArguments({
    this.parsed,
    this.remaining = const [],
    this.draftId,
    this.imagePath,
    this.rawInput,
  });

  final ParsedTransaction? parsed;
  final List<ParsedTransaction> remaining;
  final int? draftId;
  final String? imagePath;
  final String? rawInput;
}
