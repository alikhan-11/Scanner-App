import 'dart:io';
import 'dart:typed_data';
import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../models/scan_page_model.dart';
import '../models/document_model.dart';
import '../services/image_filter_service.dart';
import '../services/storage_service.dart';
import 'document_controller.dart';
import 'settings_controller.dart';

class ScannerController extends ChangeNotifier {
  static final ScannerController _instance = ScannerController._internal();
  factory ScannerController() => _instance;
  ScannerController._internal();

  final ImagePicker _picker = ImagePicker();
  final ImageFilterService _filterService = ImageFilterService();
  final StorageService _storageService = StorageService();
  final Uuid _uuid = const Uuid();

  final List<ScanPageModel> _scannedPages = [];
  int _currentPageIndex = 0;
  bool _isProcessing = false;
  String _documentTitle = 'New Scanned Document';

  List<ScanPageModel> get scannedPages => List.unmodifiable(_scannedPages);
  int get currentPageIndex => _currentPageIndex;
  bool get isProcessing => _isProcessing;
  String get documentTitle => _documentTitle;
  int get pageCount => _scannedPages.length;

  ScanPageModel? get currentPage =>
      _scannedPages.isNotEmpty && _currentPageIndex < _scannedPages.length
          ? _scannedPages[_currentPageIndex]
          : null;

  void setDocumentTitle(String title) {
    _documentTitle = title;
    notifyListeners();
  }

  void setCurrentPageIndex(int index) {
    if (index >= 0 && index < _scannedPages.length) {
      _currentPageIndex = index;
      notifyListeners();
    }
  }

  void resetScanSession() {
    _scannedPages.clear();
    _currentPageIndex = 0;
    _documentTitle = 'Scan ${DateTime.now().month}/${DateTime.now().day} ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}';
    _isProcessing = false;
    notifyListeners();
  }

  /// Native scan using cunning_document_scanner
  Future<List<String>?> scanWithCunningScanner({int? maxPages}) async {
    _isProcessing = true;
    notifyListeners();

    try {
      final List<String>? pictures = await CunningDocumentScanner.getPictures();
      if (pictures != null && pictures.isNotEmpty) {
        for (final path in pictures) {
          final file = File(path);
          if (await file.exists()) {
            final bytes = await file.readAsBytes();
            final pageId = _uuid.v4();
            final savedPath = await _storageService.saveImageFile(bytes, 'scan_$pageId.jpg');

            final newPage = ScanPageModel(
              id: pageId,
              originalImagePath: savedPath.isNotEmpty ? savedPath : path,
              memoryBytes: bytes,
              filterMode: PageFilterMode.original,
            );
            _scannedPages.add(newPage);
          }
        }
        if (_scannedPages.isNotEmpty) {
          _currentPageIndex = _scannedPages.length - 1;
        }
        return pictures;
      }
    } catch (e) {
      debugPrint('Cunning document scanner error or unsupported platform: $e');
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
    return null;
  }

  /// Capture a page using Camera
  Future<bool> captureFromCamera() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 92,
      );
      if (photo != null) {
        await _addPageFromXFile(photo);
        return true;
      }
    } catch (e) {
      debugPrint('Camera capture error: $e');
    }
    return false;
  }

  /// Import images from Gallery (supports multiple selection)
  Future<int> importFromGallery({bool allowMultiple = true}) async {
    try {
      if (allowMultiple) {
        final List<XFile> images = await _picker.pickMultiImage(imageQuality: 92);
        if (images.isNotEmpty) {
          for (final img in images) {
            await _addPageFromXFile(img);
          }
          return images.length;
        }
      } else {
        final XFile? image = await _picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 92,
        );
        if (image != null) {
          await _addPageFromXFile(image);
          return 1;
        }
      }
    } catch (e) {
      debugPrint('Gallery import error: $e');
    }
    return 0;
  }

  Future<void> _addPageFromXFile(XFile file) async {
    _isProcessing = true;
    notifyListeners();

    try {
      final bytes = await file.readAsBytes();
      final pageId = _uuid.v4();
      final savedPath = await _storageService.saveImageFile(bytes, 'scan_$pageId.jpg');

      final newPage = ScanPageModel(
        id: pageId,
        originalImagePath: savedPath.isNotEmpty ? savedPath : file.path,
        memoryBytes: bytes,
        filterMode: PageFilterMode.original,
      );

      _scannedPages.add(newPage);
      _currentPageIndex = _scannedPages.length - 1;
    } catch (e) {
      debugPrint('Error adding page: $e');
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  /// Add page directly from memory bytes (for crop or synthesized scans)
  Future<void> addPageFromBytes(Uint8List bytes) async {
    _isProcessing = true;
    notifyListeners();

    try {
      final pageId = _uuid.v4();
      final savedPath = await _storageService.saveImageFile(bytes, 'scan_$pageId.jpg');

      final newPage = ScanPageModel(
        id: pageId,
        originalImagePath: savedPath,
        memoryBytes: bytes,
        filterMode: PageFilterMode.original,
      );

      _scannedPages.add(newPage);
      _currentPageIndex = _scannedPages.length - 1;
    } catch (e) {
      debugPrint('Error adding page from bytes: $e');
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  /// Apply filter to current active page
  Future<void> applyFilterToCurrentPage(PageFilterMode filterMode) async {
    if (currentPage == null) return;
    final page = currentPage!;
    _isProcessing = true;
    notifyListeners();

    try {
      Uint8List? sourceBytes = page.memoryBytes;

      if (sourceBytes != null) {
        final processedBytes = await _filterService.processImageBytes(
          inputBytes: sourceBytes,
          filterMode: filterMode,
          rotationDegrees: page.rotationDegrees,
        );

        if (processedBytes != null) {
          final processedPath = await _storageService.saveImageFile(
            processedBytes,
            'processed_${page.id}_${filterMode.name}.jpg',
          );

          page.filterMode = filterMode;
          page.processedImagePath = processedPath;
          page.memoryBytes = processedBytes;
        }
      }
    } catch (e) {
      debugPrint('Error applying filter: $e');
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  /// Rotate current page by 90 degrees
  Future<void> rotateCurrentPage() async {
    if (currentPage == null) return;
    final page = currentPage!;
    _isProcessing = true;
    notifyListeners();

    try {
      page.rotationDegrees = (page.rotationDegrees + 90) % 360;
      if (page.memoryBytes != null) {
        final rotatedBytes = await _filterService.processImageBytes(
          inputBytes: page.memoryBytes!,
          filterMode: page.filterMode,
          rotationDegrees: 90,
        );
        if (rotatedBytes != null) {
          page.memoryBytes = rotatedBytes;
        }
      }
    } catch (e) {
      debugPrint('Error rotating page: $e');
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  /// Delete current page
  void removeCurrentPage() {
    if (_scannedPages.isEmpty) return;
    _scannedPages.removeAt(_currentPageIndex);
    if (_currentPageIndex >= _scannedPages.length && _scannedPages.isNotEmpty) {
      _currentPageIndex = _scannedPages.length - 1;
    }
    notifyListeners();
  }

  /// Finalize and save the scanned pages as a new Document
  Future<DocumentModel?> saveAsDocument() async {
    if (_scannedPages.isEmpty) return null;

    final doc = await DocumentController().createDocument(
      title: _documentTitle,
      pages: List.from(_scannedPages),
    );

    SettingsController().incrementScanCount();
    resetScanSession();
    return doc;
  }
}
