import 'dart:io';
import 'dart:typed_data';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;

import '../domain/parsed_transaction.dart';
import 'ai_expense_service.dart';

/// Receipt OCR routing signals used to decide between OCR text and Gemini vision.
class OcrSignals {
  const OcrSignals({
    required this.text,
    required this.arabicShare,
    required this.hasTotalLikeNumber,
  });

  final String text;
  final double arabicShare;
  final bool hasTotalLikeNumber;

  bool get useVision =>
      text.trim().length < 20 || arabicShare > 0.2 || !hasTotalLikeNumber;
}

/// Extracts text on-device, strips image metadata, and structures receipts.
class ReceiptExtractor {
  const ReceiptExtractor(this._ai);
  final AiExpenseService _ai;

  Future<ParsedTransaction> extract(
    File imageFile, {
    required DateTime currentDate,
    required String defaultCurrency,
  }) async {
    final bytes = await imageFile.readAsBytes();
    final cleanBytes = _stripMetadata(bytes);
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    late final String text;
    try {
      final result = await recognizer.processImage(
        InputImage.fromFilePath(imageFile.path),
      );
      text = result.text;
    } finally {
      await recognizer.close();
    }
    final signals = assessOcr(text);
    return _ai.parseReceipt(
      cleanBytes,
      currentDate: currentDate,
      defaultCurrency: defaultCurrency,
      ocrText: signals.text,
      useImage: signals.useVision,
    );
  }

  static OcrSignals assessOcr(String text) {
    final normalized = text;
    final letters = normalized.runes.where((rune) {
      final character = String.fromCharCode(rune);
      return RegExp(r'[A-Za-z\u0600-\u06FF]').hasMatch(character);
    }).length;
    final arabic = normalized.runes.where(
      (rune) => rune >= 0x0600 && rune <= 0x06FF,
    ).length;
    final arabicShare = letters == 0 ? 0.0 : arabic / letters;
    final hasTotal = RegExp(
      r'\b(total|amount due|grand total|الإجمالي|المجموع)\b.{0,30}\d',
      caseSensitive: false,
    ).hasMatch(normalized);
    return OcrSignals(
      text: normalized,
      arabicShare: arabicShare,
      hasTotalLikeNumber: hasTotal,
    );
  }

  Uint8List _stripMetadata(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw const FormatException('Unsupported or unreadable receipt image.');
    }
    return Uint8List.fromList(img.encodeJpg(decoded, quality: 90));
  }
}
