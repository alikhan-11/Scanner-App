class AppConstants {
  static const String appName = 'AI Scanner & Doc Assistant';
  static const String appTagline = 'Smart Document Scanner, OCR & AI Studio';
  static const String appVersion = '1.0.0';

  // Built-in AI API Key
  static const String geminiApiKey = 'AQ.Ab8RN6IIZx2Ew4wi23Mc7Pkc0RZHROMKZ1agwMLZX1aOAPGsGQ';

  // AI Models
  static const String defaultAiModel = 'gemini-3.5-flash';
  static const String fallbackAiModel = 'gemini-3.6-flash';
  static const String gptModel = 'gpt-4o-mini';

  // Default Languages for Translation
  static const Map<String, String> supportedLanguages = {
    'Spanish': 'es',
    'French': 'fr',
    'German': 'de',
    'Italian': 'it',
    'Portuguese': 'pt',
    'Russian': 'ru',
    'Chinese (Simplified)': 'zh',
    'Japanese': 'ja',
    'Korean': 'ko',
    'Arabic': 'ar',
    'Hindi': 'hi',
    'Bengali': 'bn',
    'Urdu': 'ur',
    'Turkish': 'tr',
    'Dutch': 'nl',
    'Polish': 'pl',
    'Vietnamese': 'vi',
    'Thai': 'th',
    'Indonesian': 'id',
    'Greek': 'el',
    'Hebrew': 'he',
    'Swedish': 'sv',
    'Norwegian': 'no',
    'Danish': 'da',
    'Finnish': 'fi',
  };

  // AI Rewrite Tone Presets
  static const List<Map<String, dynamic>> rewriteTones = [
    {
      'id': 'professional',
      'label': 'Professional',
      'icon': '💼',
      'description': 'Polished, clear, and business-ready language.',
    },
    {
      'id': 'formal',
      'label': 'Formal',
      'icon': '📜',
      'description': 'Academic and legal standard formulation.',
    },
    {
      'id': 'simple',
      'label': 'Simple',
      'icon': '💡',
      'description': 'Plain English, easy to understand for anyone.',
    },
    {
      'id': 'shorten',
      'label': 'Shorten',
      'icon': '✂️',
      'description': 'Concise version retaining core meaning.',
    },
    {
      'id': 'expand',
      'label': 'Expand',
      'icon': '🔍',
      'description': 'Elaborated with context and explanatory depth.',
    },
    {
      'id': 'grammar',
      'label': 'Grammar Fix',
      'icon': '✨',
      'description': 'Fixes typos, punctuation, and syntax errors.',
    },
  ];

  // Quick Chat Prompts for Ask AI
  static const List<String> quickAiPrompts = [
    'What is the main point of this document?',
    'Summarize the important dates and deadlines.',
    'Explain this document in simple language.',
    'Extract all action items or next steps.',
    'List all key figures, numbers, and amounts mentioned.',
    'What are the obligations or risks stated?',
  ];

  // PDF Quality Presets
  static const Map<String, double> pdfCompressionFactors = {
    'High Quality (300 DPI)': 0.95,
    'Balanced (150 DPI)': 0.75,
    'Compact / Small Size (72 DPI)': 0.50,
  };
}
