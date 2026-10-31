import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/ai_models.dart';
import '../models/chat_message_model.dart';
import '../models/document_model.dart';
import '../services/gemini_ai_service.dart';
import 'document_controller.dart';
import 'settings_controller.dart';

class AIController extends ChangeNotifier {
  static final AIController _instance = AIController._internal();
  factory AIController() => _instance;
  AIController._internal();

  final GeminiAIService _aiService = GeminiAIService();
  final Uuid _uuid = const Uuid();

  // Summary State
  AISummaryModel? _currentSummary;
  SummaryLength _selectedSummaryLength = SummaryLength.medium;
  bool _isSummarizing = false;

  // Translation State
  AITranslationModel? _currentTranslation;
  String _selectedTargetLanguage = 'Spanish';
  bool _isTranslating = false;

  // Rewrite State
  AIRewriteModel? _currentRewrite;
  String _selectedToneId = 'professional';
  bool _isRewriting = false;

  // Ask AI Chat State
  List<ChatMessageModel> _chatMessages = [];
  bool _isAskingQuestion = false;

  String? _errorMessage;

  // Getters
  AISummaryModel? get currentSummary => _currentSummary;
  SummaryLength get selectedSummaryLength => _selectedSummaryLength;
  bool get isSummarizing => _isSummarizing;

  AITranslationModel? get currentTranslation => _currentTranslation;
  String get selectedTargetLanguage => _selectedTargetLanguage;
  bool get isTranslating => _isTranslating;

  AIRewriteModel? get currentRewrite => _currentRewrite;
  String get selectedToneId => _selectedToneId;
  bool get isRewriting => _isRewriting;

  List<ChatMessageModel> get chatMessages => List.unmodifiable(_chatMessages);
  bool get isAskingQuestion => _isAskingQuestion;
  String? get errorMessage => _errorMessage;

  void setSummaryLength(SummaryLength length) {
    _selectedSummaryLength = length;
    notifyListeners();
  }

  void setTargetLanguage(String language) {
    _selectedTargetLanguage = language;
    notifyListeners();
  }

  void setRewriteTone(String toneId) {
    _selectedToneId = toneId;
    notifyListeners();
  }

  String _resolveDocumentText(DocumentModel document) {
    if (document.ocrFullText != null && document.ocrFullText!.trim().isNotEmpty) {
      return document.ocrFullText!.trim();
    }
    if (document.pages.isNotEmpty) {
      final pageTexts = document.pages
          .map((p) => p.extractedText ?? '')
          .where((t) => t.trim().isNotEmpty)
          .join('\n\n');
      if (pageTexts.trim().isNotEmpty) return pageTexts.trim();
    }
    return document.title.trim();
  }

  void loadDocumentState(DocumentModel document) {
    _currentSummary = document.summary;
    _currentTranslation = document.translations.isNotEmpty ? document.translations.last : null;
    _currentRewrite = document.rewrites.isNotEmpty ? document.rewrites.last : null;
    _chatMessages = List.from(document.chatMessages);
    _errorMessage = null;
    notifyListeners();
  }

  /// 1. Generate Summary
  Future<void> generateSummary(DocumentModel document, {SummaryLength? length}) async {
    final text = _resolveDocumentText(document);
    if (text.isEmpty) {
      _errorMessage = 'No document text found to summarize.';
      notifyListeners();
      return;
    }

    final targetLength = length ?? _selectedSummaryLength;
    _selectedSummaryLength = targetLength;
    _isSummarizing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final apiKey = SettingsController().geminiApiKey;
      final model = SettingsController().selectedAiModel;

      final summary = await _aiService.summarizeDocument(
        documentText: text,
        length: targetLength,
        apiKey: apiKey,
        model: model,
      );

      _currentSummary = summary;
      final updatedDoc = document.copyWith(summary: summary, ocrFullText: text);
      await DocumentController().updateDocument(updatedDoc);
      SettingsController().incrementAiRequestCount();
    } catch (e) {
      _errorMessage = 'Failed to generate summary: $e';
      debugPrint('Summarize error: $e');
    } finally {
      _isSummarizing = false;
      notifyListeners();
    }
  }

  /// 2. Translate Document Text
  Future<void> translateText(DocumentModel document, {String? targetLanguage}) async {
    final text = _resolveDocumentText(document);
    if (text.isEmpty) {
      _errorMessage = 'No document text found to translate.';
      notifyListeners();
      return;
    }

    final target = targetLanguage ?? _selectedTargetLanguage;
    _selectedTargetLanguage = target;
    _isTranslating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final apiKey = SettingsController().geminiApiKey;
      final model = SettingsController().selectedAiModel;

      final translation = await _aiService.translateDocument(
        text: text,
        targetLanguage: target,
        apiKey: apiKey,
        model: model,
      );

      _currentTranslation = translation;
      final updatedTranslations = List<AITranslationModel>.from(document.translations)..add(translation);
      final updatedDoc = document.copyWith(translations: updatedTranslations, ocrFullText: text);
      await DocumentController().updateDocument(updatedDoc);
      SettingsController().incrementAiRequestCount();
    } catch (e) {
      _errorMessage = 'Translation failed: $e';
      debugPrint('Translation error: $e');
    } finally {
      _isTranslating = false;
      notifyListeners();
    }
  }

  /// 3. Rewrite Document Text
  Future<void> rewriteText(DocumentModel document, {String? toneId}) async {
    final text = _resolveDocumentText(document);
    if (text.isEmpty) {
      _errorMessage = 'No document text found to rewrite.';
      notifyListeners();
      return;
    }

    final tone = toneId ?? _selectedToneId;
    _selectedToneId = tone;
    _isRewriting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final apiKey = SettingsController().geminiApiKey;
      final model = SettingsController().selectedAiModel;

      final rewrite = await _aiService.rewriteDocument(
        text: text,
        toneId: tone,
        apiKey: apiKey,
        model: model,
      );

      _currentRewrite = rewrite;
      final updatedRewrites = List<AIRewriteModel>.from(document.rewrites)..add(rewrite);
      final updatedDoc = document.copyWith(rewrites: updatedRewrites, ocrFullText: text);
      await DocumentController().updateDocument(updatedDoc);
      SettingsController().incrementAiRequestCount();
    } catch (e) {
      _errorMessage = 'Rewrite failed: $e';
      debugPrint('Rewrite error: $e');
    } finally {
      _isRewriting = false;
      notifyListeners();
    }
  }

  /// 4. Ask AI Document Question (Interactive Q&A)
  Future<void> askQuestion(DocumentModel document, String question) async {
    if (question.trim().isEmpty) return;

    final docContext = _resolveDocumentText(document);

    // Add User Message
    final userMessage = ChatMessageModel(
      id: _uuid.v4(),
      role: MessageRole.user,
      content: question.trim(),
    );

    _chatMessages.add(userMessage);
    _isAskingQuestion = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final apiKey = SettingsController().geminiApiKey;
      final model = SettingsController().selectedAiModel;

      final answer = await _aiService.askDocumentQuestion(
        documentContext: docContext,
        history: _chatMessages,
        question: question.trim(),
        apiKey: apiKey,
        model: model,
      );

      final assistantMessage = ChatMessageModel(
        id: _uuid.v4(),
        role: MessageRole.assistant,
        content: answer,
      );

      _chatMessages.add(assistantMessage);

      // Save messages to document
      final updatedDoc = document.copyWith(chatMessages: List.from(_chatMessages));
      await DocumentController().updateDocument(updatedDoc);
      SettingsController().incrementAiRequestCount();
    } catch (e) {
      _errorMessage = 'Ask AI failed: $e';
      debugPrint('Ask AI error: $e');
    } finally {
      _isAskingQuestion = false;
      notifyListeners();
    }
  }

  void clearChat(DocumentModel document) async {
    _chatMessages.clear();
    final updatedDoc = document.copyWith(chatMessages: []);
    await DocumentController().updateDocument(updatedDoc);
    notifyListeners();
  }
}
