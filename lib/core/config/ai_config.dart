/// Central configuration for Firebase AI Logic.
abstract final class AiConfig {
  /// Verify the currently supported Firebase AI model ID before release.
  static const modelName = 'gemini-3.5-flash-lite';

  static const lowConfidenceThreshold = 0.7;
}
