import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/document_model.dart';
import '../models/scan_page_model.dart';
import '../services/storage_service.dart';

class DocumentController extends ChangeNotifier {
  static final DocumentController _instance = DocumentController._internal();
  factory DocumentController() => _instance;
  DocumentController._internal();

  final StorageService _storageService = StorageService();
  final Uuid _uuid = const Uuid();

  List<DocumentModel> _documents = [];
  DocumentModel? _selectedDocument;
  String _searchQuery = '';
  bool _isLoading = true;

  List<DocumentModel> get documents => _documents;
  DocumentModel? get selectedDocument => _selectedDocument;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;

  List<DocumentModel> get filteredDocuments {
    if (_searchQuery.trim().isEmpty) {
      return List.unmodifiable(_documents);
    }
    final q = _searchQuery.toLowerCase().trim();
    return _documents.where((doc) {
      final matchesTitle = doc.title.toLowerCase().contains(q);
      final matchesOcr = doc.ocrFullText?.toLowerCase().contains(q) ?? false;
      final matchesTags = doc.tags.any((tag) => tag.toLowerCase().contains(q));
      final matchesSummary = doc.summary?.summaryText.toLowerCase().contains(q) ?? false;
      return matchesTitle || matchesOcr || matchesTags || matchesSummary;
    }).toList();
  }

  List<DocumentModel> get recentDocuments {
    final list = List<DocumentModel>.from(_documents);
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list.take(6).toList();
  }

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    _documents = await _storageService.loadDocuments();
    _documents.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    _isLoading = false;
    notifyListeners();
  }

  void selectDocument(DocumentModel? document) {
    _selectedDocument = document;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<DocumentModel> createDocument({
    required String title,
    required List<ScanPageModel> pages,
    String? ocrText,
  }) async {
    final newDoc = DocumentModel(
      id: _uuid.v4(),
      title: title.trim().isNotEmpty ? title : 'Scan ${DateTime.now().month}/${DateTime.now().day} ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
      pages: pages,
      ocrFullText: ocrText,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    _documents.insert(0, newDoc);
    _selectedDocument = newDoc;
    await _storageService.saveDocuments(_documents);
    notifyListeners();
    return newDoc;
  }

  Future<void> updateDocument(DocumentModel updatedDoc) async {
    final index = _documents.indexWhere((d) => d.id == updatedDoc.id);
    if (index != -1) {
      _documents[index] = updatedDoc.copyWith();
      if (_selectedDocument?.id == updatedDoc.id) {
        _selectedDocument = _documents[index];
      }
      await _storageService.saveDocuments(_documents);
      notifyListeners();
    }
  }

  Future<void> renameDocument(String id, String newTitle) async {
    final index = _documents.indexWhere((d) => d.id == id);
    if (index != -1) {
      _documents[index].title = newTitle;
      _documents[index].updatedAt = DateTime.now();
      if (_selectedDocument?.id == id) {
        _selectedDocument = _documents[index];
      }
      await _storageService.saveDocuments(_documents);
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(String id) async {
    final index = _documents.indexWhere((d) => d.id == id);
    if (index != -1) {
      _documents[index].isFavorite = !_documents[index].isFavorite;
      _documents[index].updatedAt = DateTime.now();
      if (_selectedDocument?.id == id) {
        _selectedDocument = _documents[index];
      }
      await _storageService.saveDocuments(_documents);
      notifyListeners();
    }
  }

  Future<void> deleteDocument(String id) async {
    final doc = _documents.firstWhere((d) => d.id == id, orElse: () => DocumentModel(id: '', title: '', pages: []));
    if (doc.id.isNotEmpty) {
      // Clean up files
      for (final p in doc.pages) {
        if (p.originalImagePath.isNotEmpty) {
          await _storageService.deleteFile(p.originalImagePath);
        }
        if (p.processedImagePath != null && p.processedImagePath!.isNotEmpty) {
          await _storageService.deleteFile(p.processedImagePath!);
        }
      }
      if (doc.generatedPdfPath != null && doc.generatedPdfPath!.isNotEmpty) {
        await _storageService.deleteFile(doc.generatedPdfPath!);
      }

      _documents.removeWhere((d) => d.id == id);
      if (_selectedDocument?.id == id) {
        _selectedDocument = null;
      }
      await _storageService.saveDocuments(_documents);
      notifyListeners();
    }
  }

  Future<void> deleteMultipleDocuments(List<String> ids) async {
    for (final id in ids) {
      await deleteDocument(id);
    }
  }

  Future<void> clearAllHistory() async {
    for (final doc in _documents) {
      for (final p in doc.pages) {
        if (p.originalImagePath.isNotEmpty) {
          await _storageService.deleteFile(p.originalImagePath);
        }
      }
    }
    _documents.clear();
    _selectedDocument = null;
    await _storageService.saveDocuments(_documents);
    notifyListeners();
  }
}
