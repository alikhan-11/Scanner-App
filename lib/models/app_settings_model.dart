enum SubscriptionTier {
  free,
  premium,
}

enum OCREnginePreference {
  auto,
  onDeviceMLKit,
  cloudGeminiVision,
}

class AppSettingsModel {
  final String selectedAiModel;
  final OCREnginePreference ocrEngine;
  final SubscriptionTier subscriptionTier;
  final bool isDarkMode;
  final String defaultPdfQuality;
  final bool autoEnhanceScans;
  final int scansCompleted;
  final int aiRequestsCount;

  AppSettingsModel({
    this.selectedAiModel = 'gemini-2.0-flash',
    this.ocrEngine = OCREnginePreference.auto,
    this.subscriptionTier = SubscriptionTier.free,
    this.isDarkMode = true,
    this.defaultPdfQuality = 'Balanced (150 DPI)',
    this.autoEnhanceScans = true,
    this.scansCompleted = 0,
    this.aiRequestsCount = 0,
  });

  bool get isPremium => subscriptionTier == SubscriptionTier.premium;

  Map<String, dynamic> toJson() => {
    'selectedAiModel': selectedAiModel,
    'ocrEngine': ocrEngine.name,
    'subscriptionTier': subscriptionTier.name,
    'isDarkMode': isDarkMode,
    'defaultPdfQuality': defaultPdfQuality,
    'autoEnhanceScans': autoEnhanceScans,
    'scansCompleted': scansCompleted,
    'aiRequestsCount': aiRequestsCount,
  };

  factory AppSettingsModel.fromJson(Map<String, dynamic> json) => AppSettingsModel(
    selectedAiModel: json['selectedAiModel'] as String? ?? 'gemini-2.0-flash',
    ocrEngine: OCREnginePreference.values.firstWhere(
      (e) => e.name == json['ocrEngine'],
      orElse: () => OCREnginePreference.auto,
    ),
    subscriptionTier: SubscriptionTier.values.firstWhere(
      (e) => e.name == json['subscriptionTier'],
      orElse: () => SubscriptionTier.free,
    ),
    isDarkMode: json['isDarkMode'] as bool? ?? true,
    defaultPdfQuality: json['defaultPdfQuality'] as String? ?? 'Balanced (150 DPI)',
    autoEnhanceScans: json['autoEnhanceScans'] as bool? ?? true,
    scansCompleted: (json['scansCompleted'] as num?)?.toInt() ?? 0,
    aiRequestsCount: (json['aiRequestsCount'] as num?)?.toInt() ?? 0,
  );

  AppSettingsModel copyWith({
    String? selectedAiModel,
    OCREnginePreference? ocrEngine,
    SubscriptionTier? subscriptionTier,
    bool? isDarkMode,
    String? defaultPdfQuality,
    bool? autoEnhanceScans,
    int? scansCompleted,
    int? aiRequestsCount,
  }) {
    return AppSettingsModel(
      selectedAiModel: selectedAiModel ?? this.selectedAiModel,
      ocrEngine: ocrEngine ?? this.ocrEngine,
      subscriptionTier: subscriptionTier ?? this.subscriptionTier,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      defaultPdfQuality: defaultPdfQuality ?? this.defaultPdfQuality,
      autoEnhanceScans: autoEnhanceScans ?? this.autoEnhanceScans,
      scansCompleted: scansCompleted ?? this.scansCompleted,
      aiRequestsCount: aiRequestsCount ?? this.aiRequestsCount,
    );
  }
}
