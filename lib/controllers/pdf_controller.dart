import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/document_model.dart';
import '../services/pdf_service.dart';
import '../utils/helpers.dart';
import 'document_controller.dart';

class PDFController extends ChangeNotifier {
  static final PDFController _instance = PDFController._internal();
  factory PDFController() => _instance;
  PDFController._internal();

  final PDFService _pdfService = PDFService();

  Uint8List? _previewPdfBytes;
  String? _savedPdfPath;
  bool _isGenerating = false;
  String? _errorMessage;

  // Options
  String _selectedQuality = 'Balanced (150 DPI)';
  bool _includeOcrText = true;
  bool _addWatermark = false;
  String _pdfTitle = '';

  Uint8List? get previewPdfBytes => _previewPdfBytes;
  String? get savedPdfPath => _savedPdfPath;
  bool get isGenerating => _isGenerating;
  String? get errorMessage => _errorMessage;

  String get selectedQuality => _selectedQuality;
  bool get includeOcrText => _includeOcrText;
  bool get addWatermark => _addWatermark;
  String get pdfTitle => _pdfTitle;

  void setQuality(String quality) {
    _selectedQuality = quality;
    notifyListeners();
  }

  void toggleIncludeOcrText(bool value) {
    _includeOcrText = value;
    notifyListeners();
  }

  void toggleWatermark(bool value) {
    _addWatermark = value;
    notifyListeners();
  }

  void setPdfTitle(String title) {
    _pdfTitle = title;
    notifyListeners();
  }

  /// Generates the in-memory PDF for preview
  Future<void> generatePreview(DocumentModel document) async {
    _isGenerating = true;
    _errorMessage = null;
    _pdfTitle = document.title;
    notifyListeners();

    try {
      final bytes = await _pdfService.generatePdfBytes(
        document: document,
        quality: _selectedQuality,
        includeOcrTextPage: _includeOcrText,
        addWatermark: _addWatermark,
        customTitle: _pdfTitle.isNotEmpty ? _pdfTitle : document.title,
      );

      _previewPdfBytes = bytes;
    } catch (e) {
      _errorMessage = 'PDF preview generation failed: $e';
      debugPrint('PDF preview error: $e');
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  /// Exports and saves the PDF to device file system
  Future<String?> exportAndSavePdf(DocumentModel document) async {
    _isGenerating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final path = await _pdfService.createAndSavePdf(
        document: document,
        quality: _selectedQuality,
        includeOcrTextPage: _includeOcrText,
        addWatermark: _addWatermark,
        customTitle: _pdfTitle.isNotEmpty ? _pdfTitle : document.title,
      );

      _savedPdfPath = path;

      final updatedDoc = document.copyWith(generatedPdfPath: path);
      await DocumentController().updateDocument(updatedDoc);

      return path;
    } catch (e) {
      _errorMessage = 'Failed to save PDF: $e';
      debugPrint('PDF export error: $e');
      return null;
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  /// Native Share PDF File
  Future<void> sharePdf(DocumentModel document) async {
    String? path = _savedPdfPath ?? document.generatedPdfPath;
    if (path == null || path.isEmpty) {
      path = await exportAndSavePdf(document);
    }

    if (path != null && path.isNotEmpty) {
      await Helpers.shareFile(path, subject: '${document.title}.pdf');
    }
  }

  /// Native Print PDF
  Future<void> printPdf(DocumentModel document) async {
    await _pdfService.printDocument(document);
  }

  void reset() {
    _previewPdfBytes = null;
    _savedPdfPath = null;
    _isGenerating = false;
    _errorMessage = null;
    notifyListeners();
  }
}
