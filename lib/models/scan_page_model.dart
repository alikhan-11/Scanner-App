import 'dart:typed_data';

enum PageFilterMode {
  original,
  magicColor,
  blackAndWhite,
  grayscale,
}

class ScanPageModel {
  final String id;
  String originalImagePath;
  String? processedImagePath;
  Uint8List? memoryBytes;
  PageFilterMode filterMode;
  int rotationDegrees;
  String? extractedText;
  DateTime createdAt;

  ScanPageModel({
    required this.id,
    required this.originalImagePath,
    this.processedImagePath,
    this.memoryBytes,
    this.filterMode = PageFilterMode.original,
    this.rotationDegrees = 0,
    this.extractedText,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  String get effectiveImagePath => processedImagePath ?? originalImagePath;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'originalImagePath': originalImagePath,
      'processedImagePath': processedImagePath,
      'filterMode': filterMode.name,
      'rotationDegrees': rotationDegrees,
      'extractedText': extractedText,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ScanPageModel.fromJson(Map<String, dynamic> json) {
    return ScanPageModel(
      id: json['id'] as String,
      originalImagePath: json['originalImagePath'] as String,
      processedImagePath: json['processedImagePath'] as String?,
      filterMode: PageFilterMode.values.firstWhere(
        (e) => e.name == json['filterMode'],
        orElse: () => PageFilterMode.original,
      ),
      rotationDegrees: (json['rotationDegrees'] as num?)?.toInt() ?? 0,
      extractedText: json['extractedText'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  ScanPageModel copyWith({
    String? originalImagePath,
    String? processedImagePath,
    Uint8List? memoryBytes,
    PageFilterMode? filterMode,
    int? rotationDegrees,
    String? extractedText,
  }) {
    return ScanPageModel(
      id: id,
      originalImagePath: originalImagePath ?? this.originalImagePath,
      processedImagePath: processedImagePath ?? this.processedImagePath,
      memoryBytes: memoryBytes ?? this.memoryBytes,
      filterMode: filterMode ?? this.filterMode,
      rotationDegrees: rotationDegrees ?? this.rotationDegrees,
      extractedText: extractedText ?? this.extractedText,
      createdAt: createdAt,
    );
  }
}
