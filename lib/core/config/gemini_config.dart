class GeminiConfig {
  const GeminiConfig._();

  /// Pass your Gemini API key at run/build time:
  /// `flutter run --dart-define=GEMINI_API_KEY=your_key`
  static const String apiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  static const String model = 'gemini-3.5-flash-lite';
}
