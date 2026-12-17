import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/services.dart';

import '../../../core/config/ai_config.dart';

/// Produces a structured coach report from non-sensitive aggregate statistics.
class AiCoachService {
  AiCoachService()
    : _model = FirebaseAI.googleAI().generativeModel(
        model: AiConfig.modelName,
        generationConfig: GenerationConfig(
          temperature: 0.2,
          responseMimeType: 'application/json',
          responseSchema: Schema.object(
            properties: {
              'summary': Schema.string(),
              'insights': Schema.array(items: Schema.string(), maxItems: 3),
              'tips': Schema.array(items: Schema.string(), maxItems: 3),
              'savingOpportunity': Schema.string(),
            },
          ),
        ),
      );

  final GenerativeModel _model;

  Future<Map<String, dynamic>> generate({
    required Map<String, Object?> aggregates,
    required String language,
  }) async {
    final prompt = await rootBundle.loadString(
      'lib/features/ai/prompts/coach.txt',
    );
    final response = await _model.generateContent([
      Content.text(
        '$prompt\nRespond in ${language == 'ar' ? 'Arabic' : 'English'}. '
        'Use only these aggregated statistics:\n${jsonEncode(aggregates)}',
      ),
    ]);
    final text = response.text;
    if (text == null) {
      throw const FormatException('The AI coach returned an empty response.');
    }
    final decoded = jsonDecode(text);
    if (decoded is! Map<String, dynamic> ||
        decoded['summary'] is! String ||
        decoded['insights'] is! List ||
        decoded['tips'] is! List ||
        decoded['savingOpportunity'] is! String ||
        (decoded['insights'] as List).length != 3 ||
        (decoded['tips'] as List).length != 3 ||
        (decoded['insights'] as List).any((item) => item is! String) ||
        (decoded['tips'] as List).any((item) => item is! String)) {
      throw const FormatException('The AI coach report is invalid.');
    }
    return decoded;
  }
}
