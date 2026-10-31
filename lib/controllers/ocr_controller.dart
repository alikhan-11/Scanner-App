import 'package:flutter/material.dart';
import '../models/ocr_result_model.dart';
import '../models/document_model.dart';
import '../services/ocr_service.dart';
import 'document_controller.dart';
import 'settings_controller.dart';

class OCRController extends ChangeNotifier {
  static final OCRController _instance = OCRController._internal();
  factory OCRController() => _instance;
  OCRController._internal();

  final OCRService _ocrService = OCRService();

  OCRResultModel? _ocrResult;
  String _editableText = '';
  bool _isExtracting = false;
  String? _errorMessage;
  bool _useHandwritingBoost = false;

  OCRResultModel? get ocrResult => _ocrResult;
  String get editableText => _editableText;
  bool get isExtracting => _isExtracting;
  String? get errorMessage => _errorMessage;
  bool get useHandwritingBoost => _useHandwritingBoost;

  int get wordCount => _editableText.trim().isEmpty ? 0 : _editableText.trim().split(RegExp(r'\s+')).length;
  int get charCount => _editableText.length;

  void setEditableText(String text) {
    _editableText = text;
    notifyListeners();
  }

  void toggleHandwritingBoost(bool value) {
    _useHandwritingBoost = value;
    notifyListeners();
  }

  /// Extracts text from document (first page or all pages)
  Future<void> extractTextFromDocument(DocumentModel document, {int? pageIndex}) async {
    if (document.pages.isEmpty) {
      _errorMessage = 'No pages available in this document.';
      notifyListeners();
      return;
    }

    _isExtracting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final apiKey = SettingsController().geminiApiKey;
      final targetPage = (pageIndex != null && pageIndex < document.pages.length)
          ? document.pages[pageIndex]
          : document.pages.first;

      final result = await _ocrService.extractTextFromFile(
        imagePath: targetPage.effectiveImagePath,
        apiKey: apiKey,
        forceCloudVision: _useHandwritingBoost,
      );

      _ocrResult = result;
      _editableText = result.fullText;

      // Update document in DocumentController
      final updatedPages = List.from(document.pages);
      final idx = pageIndex ?? 0;
      if (idx < updatedPages.length) {
        updatedPages[idx].extractedText = result.fullText;
      }

      final updatedDoc = document.copyWith(
        ocrFullText: result.fullText,
        pages: List.from(updatedPages),
      );

      await DocumentController().updateDocument(updatedDoc);
    } catch (e) {
      _errorMessage = 'OCR extraction failed: $e';
      debugPrint('OCR extraction error: $e');
    } finally {
      _isExtracting = false;
      notifyListeners();
    }
  }

  /// Saves current edited text into document
  Future<void> saveEditedTextToDocument(DocumentModel document) async {
    final updatedDoc = document.copyWith(
      ocrFullText: _editableText,
    );
    await DocumentController().updateDocument(updatedDoc);
    notifyListeners();
  }

  void reset() {
    _ocrResult = null;
    _editableText = '';
    _isExtracting = false;
    _errorMessage = null;
    _useHandwritingBoost = false;
    notifyListeners();
  }
}
