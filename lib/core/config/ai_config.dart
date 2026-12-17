/// Central configuration for Firebase AI Logic.
abstract final class AiConfig {
  /// Verify the currently supported Firebase AI model ID before release.
  static const modelName = 'gemini-2.5-flash';

  static const lowConfidenceThreshold = 0.7;
}
