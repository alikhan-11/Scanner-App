import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/document_model.dart';
import '../models/app_settings_model.dart';

class StorageService {
  static const String _documentsKey = 'saved_documents_json_v1';
  static const String _settingsKey = 'app_settings_json_v1';

  // Singleton instance
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Document Persistence
  Future<List<DocumentModel>> loadDocuments() async {
    await init();
    try {
      final jsonString = _prefs?.getString(_documentsKey);
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }
      final List<dynamic> decoded = jsonDecode(jsonString);
      return decoded.map((item) => DocumentModel.fromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('Error loading documents: $e');
      return [];
    }
  }

  Future<bool> saveDocuments(List<DocumentModel> documents) async {
    await init();
    try {
      final List<Map<String, dynamic>> jsonList = documents.map((doc) => doc.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      return await _prefs?.setString(_documentsKey, jsonString) ?? false;
    } catch (e) {
      debugPrint('Error saving documents: $e');
      return false;
    }
  }

  // Settings Persistence
  Future<AppSettingsModel> loadSettings() async {
    await init();
    try {
      final jsonString = _prefs?.getString(_settingsKey);
      if (jsonString == null || jsonString.isEmpty) {
        return AppSettingsModel();
      }
      final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
      return AppSettingsModel.fromJson(decoded);
    } catch (e) {
      debugPrint('Error loading settings: $e');
      return AppSettingsModel();
    }
  }

  Future<bool> saveSettings(AppSettingsModel settings) async {
    await init();
    try {
      final jsonString = jsonEncode(settings.toJson());
      return await _prefs?.setString(_settingsKey, jsonString) ?? false;
    } catch (e) {
      debugPrint('Error saving settings: $e');
      return false;
    }
  }

  // File System Storage for Images & PDFs
  Future<String> getAppDocumentsDirectoryPath() async {
    if (kIsWeb) return '';
    try {
      final dir = await getApplicationDocumentsDirectory();
      return dir.path;
    } catch (e) {
      debugPrint('Error getting app directory: $e');
      return '';
    }
  }

  Future<String> saveImageFile(Uint8List bytes, String fileName) async {
    if (kIsWeb) return 'web_blob_$fileName';
    try {
      final appDir = await getAppDocumentsDirectoryPath();
      final imagesDir = Directory('$appDir/scanned_images');
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }
      final file = File('${imagesDir.path}/$fileName');
      await file.writeAsBytes(bytes);
      return file.path;
    } catch (e) {
      debugPrint('Error saving image file: $e');
      return '';
    }
  }

  Future<String> savePdfFile(Uint8List bytes, String fileName) async {
    if (kIsWeb) return 'web_pdf_$fileName';
    try {
      final appDir = await getAppDocumentsDirectoryPath();
      final pdfsDir = Directory('$appDir/generated_pdfs');
      if (!await pdfsDir.exists()) {
        await pdfsDir.create(recursive: true);
      }
      final file = File('${pdfsDir.path}/$fileName');
      await file.writeAsBytes(bytes);
      return file.path;
    } catch (e) {
      debugPrint('Error saving PDF file: $e');
      return '';
    }
  }

  Future<void> deleteFile(String path) async {
    if (kIsWeb || path.isEmpty) return;
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Error deleting file: $e');
    }
  }

  Future<void> clearAllAppData() async {
    await init();
    await _prefs?.remove(_documentsKey);
    if (!kIsWeb) {
      try {
        final appDir = await getAppDocumentsDirectoryPath();
        final imagesDir = Directory('$appDir/scanned_images');
        if (await imagesDir.exists()) {
          await imagesDir.delete(recursive: true);
        }
        final pdfsDir = Directory('$appDir/generated_pdfs');
        if (await pdfsDir.exists()) {
          await pdfsDir.delete(recursive: true);
        }
      } catch (e) {
        debugPrint('Error clearing directories: $e');
      }
    }
  }
}
