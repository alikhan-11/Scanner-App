class OCRBlock {
  final String text;
  final List<String> lines;
  final double confidence;

  OCRBlock({
    required this.text,
    this.lines = const [],
    this.confidence = 1.0,
  });

  Map<String, dynamic> toJson() => {
    'text': text,
    'lines': lines,
    'confidence': confidence,
  };

  factory OCRBlock.fromJson(Map<String, dynamic> json) => OCRBlock(
    text: json['text'] as String? ?? '',
    lines: (json['lines'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    confidence: (json['confidence'] as num?)?.toDouble() ?? 1.0,
  );
}

class OCRResultModel {
  final String fullText;
  final List<OCRBlock> blocks;
  final String detectedLanguage;
  final bool isHandwriting;
  final Duration processingTime;
  final DateTime extractedAt;

  OCRResultModel({
    required this.fullText,
    this.blocks = const [],
    this.detectedLanguage = 'en',
    this.isHandwriting = false,
    this.processingTime = Duration.zero,
    DateTime? extractedAt,
  }) : extractedAt = extractedAt ?? DateTime.now();

  int get wordCount => fullText.trim().isEmpty ? 0 : fullText.trim().split(RegExp(r'\s+')).length;
  int get charCount => fullText.length;
  int get lineCount => fullText.trim().isEmpty ? 0 : fullText.split('\n').length;

  Map<String, dynamic> toJson() => {
    'fullText': fullText,
    'blocks': blocks.map((b) => b.toJson()).toList(),
    'detectedLanguage': detectedLanguage,
    'isHandwriting': isHandwriting,
    'processingTimeMs': processingTime.inMilliseconds,
    'extractedAt': extractedAt.toIso8601String(),
  };

  factory OCRResultModel.fromJson(Map<String, dynamic> json) => OCRResultModel(
    fullText: json['fullText'] as String? ?? '',
    blocks: (json['blocks'] as List<dynamic>?)
            ?.map((b) => OCRBlock.fromJson(b as Map<String, dynamic>))
            .toList() ??
        [],
    detectedLanguage: json['detectedLanguage'] as String? ?? 'en',
    isHandwriting: json['isHandwriting'] as bool? ?? false,
    processingTime: Duration(milliseconds: (json['processingTimeMs'] as num?)?.toInt() ?? 0),
    extractedAt: json['extractedAt'] != null
        ? DateTime.tryParse(json['extractedAt'] as String) ?? DateTime.now()
        : DateTime.now(),
  );
}
