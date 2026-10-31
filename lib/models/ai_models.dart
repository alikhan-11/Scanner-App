enum SummaryLength {
  short,
  medium,
  detailed,
  keyPoints,
}

class AISummaryModel {
  final SummaryLength length;
  final String summaryText;
  final List<String> bulletPoints;
  final List<String> highlights;
  final DateTime generatedAt;

  AISummaryModel({
    required this.length,
    required this.summaryText,
    this.bulletPoints = const [],
    this.highlights = const [],
    DateTime? generatedAt,
  }) : generatedAt = generatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'length': length.name,
    'summaryText': summaryText,
    'bulletPoints': bulletPoints,
    'highlights': highlights,
    'generatedAt': generatedAt.toIso8601String(),
  };

  factory AISummaryModel.fromJson(Map<String, dynamic> json) => AISummaryModel(
    length: SummaryLength.values.firstWhere(
      (e) => e.name == json['length'],
      orElse: () => SummaryLength.medium,
    ),
    summaryText: json['summaryText'] as String? ?? '',
    bulletPoints: (json['bulletPoints'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    highlights: (json['highlights'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    generatedAt: json['generatedAt'] != null
        ? DateTime.tryParse(json['generatedAt'] as String) ?? DateTime.now()
        : DateTime.now(),
  );
}

class AITranslationModel {
  final String sourceLanguage;
  final String targetLanguage;
  final String originalText;
  final String translatedText;
  final DateTime translatedAt;

  AITranslationModel({
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.originalText,
    required this.translatedText,
    DateTime? translatedAt,
  }) : translatedAt = translatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'sourceLanguage': sourceLanguage,
    'targetLanguage': targetLanguage,
    'originalText': originalText,
    'translatedText': translatedText,
    'translatedAt': translatedAt.toIso8601String(),
  };

  factory AITranslationModel.fromJson(Map<String, dynamic> json) => AITranslationModel(
    sourceLanguage: json['sourceLanguage'] as String? ?? 'auto',
    targetLanguage: json['targetLanguage'] as String? ?? 'en',
    originalText: json['originalText'] as String? ?? '',
    translatedText: json['translatedText'] as String? ?? '',
    translatedAt: json['translatedAt'] != null
        ? DateTime.tryParse(json['translatedAt'] as String) ?? DateTime.now()
        : DateTime.now(),
  );
}

class AIRewriteModel {
  final String toneId;
  final String originalText;
  final String rewrittenText;
  final List<String> improvementsMade;
  final DateTime rewrittenAt;

  AIRewriteModel({
    required this.toneId,
    required this.originalText,
    required this.rewrittenText,
    this.improvementsMade = const [],
    DateTime? rewrittenAt,
  }) : rewrittenAt = rewrittenAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'toneId': toneId,
    'originalText': originalText,
    'rewrittenText': rewrittenText,
    'improvementsMade': improvementsMade,
    'rewrittenAt': rewrittenAt.toIso8601String(),
  };

  factory AIRewriteModel.fromJson(Map<String, dynamic> json) => AIRewriteModel(
    toneId: json['toneId'] as String? ?? 'professional',
    originalText: json['originalText'] as String? ?? '',
    rewrittenText: json['rewrittenText'] as String? ?? '',
    improvementsMade: (json['improvementsMade'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    rewrittenAt: json['rewrittenAt'] != null
        ? DateTime.tryParse(json['rewrittenAt'] as String) ?? DateTime.now()
        : DateTime.now(),
  );
}
