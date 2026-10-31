import 'package:flutter/material.dart';
import '../models/app_settings_model.dart';
import '../services/storage_service.dart';
import '../utils/app_constants.dart';

class SettingsController extends ChangeNotifier {
  static final SettingsController _instance = SettingsController._internal();
  factory SettingsController() => _instance;
  SettingsController._internal();

  final StorageService _storageService = StorageService();
  AppSettingsModel _settings = AppSettingsModel();
  bool _isLoading = true;

  AppSettingsModel get settings => _settings;
  bool get isLoading => _isLoading;
  bool get isDarkMode => _settings.isDarkMode;
  bool get isPremium => _settings.isPremium;
  String get geminiApiKey => AppConstants.geminiApiKey;
  String get selectedAiModel => _settings.selectedAiModel;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    _settings = await _storageService.loadSettings();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateSelectedAiModel(String model) async {
    _settings = _settings.copyWith(selectedAiModel: model);
    await _storageService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> updateOcrEngine(OCREnginePreference engine) async {
    _settings = _settings.copyWith(ocrEngine: engine);
    await _storageService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> toggleDarkMode(bool isDark) async {
    _settings = _settings.copyWith(isDarkMode: isDark);
    await _storageService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> updateSubscriptionTier(SubscriptionTier tier) async {
    _settings = _settings.copyWith(subscriptionTier: tier);
    await _storageService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> updateDefaultPdfQuality(String quality) async {
    _settings = _settings.copyWith(defaultPdfQuality: quality);
    await _storageService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> toggleAutoEnhance(bool autoEnhance) async {
    _settings = _settings.copyWith(autoEnhanceScans: autoEnhance);
    await _storageService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> incrementScanCount() async {
    _settings = _settings.copyWith(scansCompleted: _settings.scansCompleted + 1);
    await _storageService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> incrementAiRequestCount() async {
    _settings = _settings.copyWith(aiRequestsCount: _settings.aiRequestsCount + 1);
    await _storageService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> clearAllData() async {
    await _storageService.clearAllAppData();
    _settings = AppSettingsModel();
    notifyListeners();
  }
}
