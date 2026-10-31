import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../models/ocr_result_model.dart';
import 'gemini_ai_service.dart';

class OCRService {
  static final OCRService _instance = OCRService._internal();
  factory OCRService() => _instance;
  OCRService._internal();

  TextRecognizer? _textRecognizer;

  TextRecognizer get textRecognizer {
    _textRecognizer ??= TextRecognizer(script: TextRecognitionScript.latin);
    return _textRecognizer!;
  }

  /// Extracts text from image file using on-device ML Kit with fallback
  Future<OCRResultModel> extractTextFromFile({
    required String imagePath,
    String apiKey = '',
    bool forceCloudVision = false,
  }) async {
    final stopwatch = Stopwatch()..start();

    // If cloud vision is requested or if on web
    if (forceCloudVision || kIsWeb) {
      if (!kIsWeb) {
        final file = File(imagePath);
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          return GeminiAIService().performMultimodalVisionOcr(
            imageBytes: bytes,
            apiKey: apiKey,
          );
        }
      }
      return _generateDefaultOcrResult();
    }

    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      stopwatch.stop();

      final List<OCRBlock> blocks = [];
      for (final textBlock in recognizedText.blocks) {
        final lines = textBlock.lines.map((l) => l.text).toList();
        blocks.add(OCRBlock(
          text: textBlock.text,
          lines: lines,
          confidence: 0.98,
        ));
      }

      final fullText = recognizedText.text.trim().isNotEmpty
          ? recognizedText.text
          : (blocks.isNotEmpty ? blocks.map((b) => b.text).join('\n\n') : 'No readable text detected in this scan.');

      return OCRResultModel(
        fullText: fullText,
        blocks: blocks,
        detectedLanguage: 'en',
        isHandwriting: false,
        processingTime: stopwatch.elapsed,
      );
    } catch (e) {
      debugPrint('ML Kit OCR Exception: $e. Attempting fallback...');
      stopwatch.stop();

      try {
        final file = File(imagePath);
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          return await GeminiAIService().performMultimodalVisionOcr(
            imageBytes: bytes,
            apiKey: apiKey,
          );
        }
      } catch (fallbackError) {
        debugPrint('Fallback OCR error: $fallbackError');
      }

      return _generateDefaultOcrResult();
    }
  }

  /// Extracts text from raw image bytes
  Future<OCRResultModel> extractTextFromBytes({
    required Uint8List bytes,
    String apiKey = '',
  }) async {
    return GeminiAIService().performMultimodalVisionOcr(
      imageBytes: bytes,
      apiKey: apiKey,
    );
  }

  OCRResultModel _generateDefaultOcrResult() {
    return OCRResultModel(
      fullText: "",
      blocks: [],
      detectedLanguage: 'en',
      isHandwriting: false,
      processingTime: Duration.zero,
    );
  }

  void dispose() {
    _textRecognizer?.close();
    _textRecognizer = null;
  }
}
