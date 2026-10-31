import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import '../models/scan_page_model.dart';

class ImageFilterService {
  static final ImageFilterService _instance = ImageFilterService._internal();
  factory ImageFilterService() => _instance;
  ImageFilterService._internal();

  /// Applies image filter (Magic Color, B&W, Grayscale) and rotation
  Future<Uint8List?> processImageBytes({
    required Uint8List inputBytes,
    required PageFilterMode filterMode,
    int rotationDegrees = 0,
    double contrast = 1.0,
    double brightness = 0.0,
  }) async {
    return compute(_processImageIsolate, _FilterParams(
      bytes: inputBytes,
      filterMode: filterMode,
      rotationDegrees: rotationDegrees,
      contrast: contrast,
      brightness: brightness,
    ));
  }

  /// Processes image from file path
  Future<Uint8List?> processImageFile({
    required String filePath,
    required PageFilterMode filterMode,
    int rotationDegrees = 0,
  }) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return null;
      final bytes = await file.readAsBytes();
      return processImageBytes(
        inputBytes: bytes,
        filterMode: filterMode,
        rotationDegrees: rotationDegrees,
      );
    } catch (e) {
      debugPrint('Error reading file for image processing: $e');
      return null;
    }
  }

  /// Crops an image with bounding coordinates
  Future<Uint8List?> cropImage({
    required Uint8List inputBytes,
    required int x,
    required int y,
    required int width,
    required int height,
  }) async {
    return compute(_cropImageIsolate, _CropParams(
      bytes: inputBytes,
      x: x,
      y: y,
      width: width,
      height: height,
    ));
  }
}

class _FilterParams {
  final Uint8List bytes;
  final PageFilterMode filterMode;
  final int rotationDegrees;
  final double contrast;
  final double brightness;

  _FilterParams({
    required this.bytes,
    required this.filterMode,
    required this.rotationDegrees,
    this.contrast = 1.0,
    this.brightness = 0.0,
  });
}

class _CropParams {
  final Uint8List bytes;
  final int x;
  final int y;
  final int width;
  final int height;

  _CropParams({
    required this.bytes,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });
}

Uint8List? _processImageIsolate(_FilterParams params) {
  try {
    img.Image? image = img.decodeImage(params.bytes);
    if (image == null) return null;

    // 1. Rotation
    if (params.rotationDegrees != 0) {
      image = img.copyRotate(image, angle: params.rotationDegrees);
    }

    // 2. Filter application
    switch (params.filterMode) {
      case PageFilterMode.original:
        break;

      case PageFilterMode.magicColor:
        // Document enhancement: boost contrast, sharpen, adjust curves for crisp paper background
        image = img.adjustColor(
          image,
          contrast: 1.25,
          saturation: 1.15,
          brightness: 1.05,
        );
        // Mild unsharp mask/sharpening for crisp text
        image = img.convolution(image, filter: [
          0, -1, 0,
          -1, 5, -1,
          0, -1, 0,
        ]);
        break;

      case PageFilterMode.grayscale:
        image = img.grayscale(image);
        image = img.adjustColor(image, contrast: 1.15, brightness: 1.02);
        break;

      case PageFilterMode.blackAndWhite:
        image = img.grayscale(image);
        // High contrast binarization / text clarity
        image = img.contrast(image, contrast: 180);
        break;
    }

    // Return encoded JPEG bytes
    return Uint8List.fromList(img.encodeJpg(image, quality: 90));
  } catch (e) {
    debugPrint('Isolate image filter error: $e');
    return params.bytes;
  }
}

Uint8List? _cropImageIsolate(_CropParams params) {
  try {
    img.Image? image = img.decodeImage(params.bytes);
    if (image == null) return null;

    final safeX = params.x.clamp(0, image.width - 1);
    final safeY = params.y.clamp(0, image.height - 1);
    final safeW = params.width.clamp(1, image.width - safeX);
    final safeH = params.height.clamp(1, image.height - safeY);

    final cropped = img.copyCrop(image, x: safeX, y: safeY, width: safeW, height: safeH);
    return Uint8List.fromList(img.encodeJpg(cropped, quality: 90));
  } catch (e) {
    debugPrint('Isolate crop error: $e');
    return params.bytes;
  }
}
