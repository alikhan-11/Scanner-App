import 'scan_page_model.dart';
import 'ai_models.dart';
import 'chat_message_model.dart';

class DocumentModel {
  final String id;
  String title;
  List<ScanPageModel> pages;
  String? ocrFullText;
  AISummaryModel? summary;
  List<AITranslationModel> translations;
  List<AIRewriteModel> rewrites;
  List<ChatMessageModel> chatMessages;
  String? generatedPdfPath;
  List<String> tags;
  bool isFavorite;
  DateTime createdAt;
  DateTime updatedAt;

  DocumentModel({
    required this.id,
    required this.title,
    required this.pages,
    this.ocrFullText,
    this.summary,
    this.translations = const [],
    this.rewrites = const [],
    this.chatMessages = const [],
    this.generatedPdfPath,
    this.tags = const [],
    this.isFavorite = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  int get pageCount => pages.length;
  bool get hasOcr => (ocrFullText != null && ocrFullText!.trim().isNotEmpty);
  bool get hasPdf => (generatedPdfPath != null && generatedPdfPath!.isNotEmpty);
  bool get hasSummary => summary != null;

  String? get thumbnailPath => pages.isNotEmpty ? pages.first.effectiveImagePath : null;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'pages': pages.map((p) => p.toJson()).toList(),
      'ocrFullText': ocrFullText,
      'summary': summary?.toJson(),
      'translations': translations.map((t) => t.toJson()).toList(),
      'rewrites': rewrites.map((r) => r.toJson()).toList(),
      'chatMessages': chatMessages.map((c) => c.toJson()).toList(),
      'generatedPdfPath': generatedPdfPath,
      'tags': tags,
      'isFavorite': isFavorite,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'Untitled Document',
      pages: (json['pages'] as List<dynamic>?)
              ?.map((p) => ScanPageModel.fromJson(p as Map<String, dynamic>))
              .toList() ??
          [],
      ocrFullText: json['ocrFullText'] as String?,
      summary: json['summary'] != null
          ? AISummaryModel.fromJson(json['summary'] as Map<String, dynamic>)
          : null,
      translations: (json['translations'] as List<dynamic>?)
              ?.map((t) => AITranslationModel.fromJson(t as Map<String, dynamic>))
              .toList() ??
          [],
      rewrites: (json['rewrites'] as List<dynamic>?)
              ?.map((r) => AIRewriteModel.fromJson(r as Map<String, dynamic>))
              .toList() ??
          [],
      chatMessages: (json['chatMessages'] as List<dynamic>?)
              ?.map((c) => ChatMessageModel.fromJson(c as Map<String, dynamic>))
              .toList() ??
          [],
      generatedPdfPath: json['generatedPdfPath'] as String?,
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      isFavorite: json['isFavorite'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  DocumentModel copyWith({
    String? title,
    List<ScanPageModel>? pages,
    String? ocrFullText,
    AISummaryModel? summary,
    List<AITranslationModel>? translations,
    List<AIRewriteModel>? rewrites,
    List<ChatMessageModel>? chatMessages,
    String? generatedPdfPath,
    List<String>? tags,
    bool? isFavorite,
  }) {
    return DocumentModel(
      id: id,
      title: title ?? this.title,
      pages: pages ?? this.pages,
      ocrFullText: ocrFullText ?? this.ocrFullText,
      summary: summary ?? this.summary,
      translations: translations ?? this.translations,
      rewrites: rewrites ?? this.rewrites,
      chatMessages: chatMessages ?? this.chatMessages,
      generatedPdfPath: generatedPdfPath ?? this.generatedPdfPath,
      tags: tags ?? this.tags,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
