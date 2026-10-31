import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../controllers/scanner_controller.dart';
import '../../utils/app_colors.dart';
import '../document/document_detail_view.dart';
import 'image_editor_view.dart';

class ScannerView extends StatefulWidget {
  const ScannerView({super.key});

  @override
  State<ScannerView> createState() => _ScannerViewState();
}

class _ScannerViewState extends State<ScannerView> with SingleTickerProviderStateMixin {
  final ScannerController _scanner = ScannerController();
  late AnimationController _pulseController;
  bool _isAutoMode = true;
  bool _isFlashOn = false;

  @override
  void initState() {
    super.initState();
    _scanner.addListener(_onStateChanged);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanner.removeListener(_onStateChanged);
    _pulseController.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _capturePhoto() async {
    final pictures = await _scanner.scanWithCunningScanner();
    if (pictures != null && pictures.isNotEmpty) {
      if (mounted) setState(() {});
      return;
    }
    final success = await _scanner.captureFromCamera();
    if (!success && mounted && _scanner.scannedPages.isEmpty) {
      // If camera capture is cancelled or on emulator/web, provide option to import from gallery or generate sample scan
      _showCaptureFallbackDialog();
    }
  }

  Future<void> _importGallery() async {
    await _scanner.importFromGallery(allowMultiple: true);
  }

  void _showCaptureFallbackDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Capture or Import Document',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please capture a photo or import an image from your gallery to scan and process.',
              style: TextStyle(fontSize: 13, color: AppColors.darkTextMuted),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _importGallery();
              },
              icon: const Icon(Icons.photo_library_rounded),
              label: const Text('Import from Gallery'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _capturePhoto();
              },
              icon: const Icon(Icons.camera_alt_rounded),
              label: const Text('Capture with Camera'),
            ),
          ],
        ),
      ),
    );
  }

  void _openImageEditor(int index) {
    _scanner.setCurrentPageIndex(index);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const ImageEditorView()),
    );
  }

  Future<void> _finalizeScan() async {
    if (_scanner.scannedPages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please capture or import at least 1 page.')),
      );
      return;
    }

    final doc = await _scanner.saveAsDocument();
    if (doc != null && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => DocumentDetailView(document: doc),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // 1. Camera Viewfinder / Simulation Area
            Positioned.fill(
              child: _buildCameraViewport(),
            ),

            // 2. Top Navigation Bar (Flash, Auto/Manual, Close)
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton.filledTonal(
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    style: IconButton.styleFrom(backgroundColor: Colors.black54),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Row(
                    children: [
                      // Auto / Manual Mode Pill
                      GestureDetector(
                        onTap: () => setState(() => _isAutoMode = !_isAutoMode),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _isAutoMode ? AppColors.secondary : Colors.white24,
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _isAutoMode ? Icons.auto_mode_rounded : Icons.touch_app_rounded,
                                color: _isAutoMode ? AppColors.secondary : Colors.white70,
                                size: 14,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _isAutoMode ? 'AUTO CROP' : 'MANUAL',
                                style: TextStyle(
                                  color: _isAutoMode ? AppColors.secondary : Colors.white70,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Flash Toggle
                      IconButton.filledTonal(
                        icon: Icon(
                          _isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                          color: _isFlashOn ? Colors.amber : Colors.white,
                        ),
                        style: IconButton.styleFrom(backgroundColor: Colors.black54),
                        onPressed: () => setState(() => _isFlashOn = !_isFlashOn),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 3. Bottom Controls Area (Gallery button, Shutter, Page Carousel, Done button)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black87, Colors.black],
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Multi-page thumbnails preview
                    if (_scanner.scannedPages.isNotEmpty) ...[
                      SizedBox(
                        height: 64,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _scanner.scannedPages.length,
                          separatorBuilder: (context, index) => const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final page = _scanner.scannedPages[index];
                            final isSelected = index == _scanner.currentPageIndex;

                            return GestureDetector(
                              onTap: () => _openImageEditor(index),
                              child: Stack(
                                children: [
                                  Container(
                                    width: 50,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isSelected ? AppColors.secondary : Colors.white38,
                                        width: isSelected ? 2 : 1,
                                      ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: page.memoryBytes != null
                                          ? Image.memory(page.memoryBytes!, fit: BoxFit.cover)
                                          : (!kIsWeb && File(page.effectiveImagePath).existsSync()
                                              ? Image.file(File(page.effectiveImagePath), fit: BoxFit.cover)
                                              : Container(color: Colors.grey.shade800)),
                                    ),
                                  ),
                                  Positioned(
                                    top: 2,
                                    right: 2,
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(
                                        color: Colors.black87,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        '${index + 1}',
                                        style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Shutter Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Gallery Button
                        IconButton(
                          icon: const Icon(Icons.photo_library_outlined, color: Colors.white, size: 28),
                          tooltip: 'Gallery',
                          onPressed: _importGallery,
                        ),

                        // Large Shutter Button with outer glow ring
                        GestureDetector(
                          onTap: _scanner.isProcessing ? null : _capturePhoto,
                          child: AnimatedBuilder(
                            animation: _pulseController,
                            builder: (context, child) {
                              return Container(
                                width: 76,
                                height: 76,
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    width: 3.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(alpha: 0.3 * _pulseController.value),
                                      blurRadius: 16,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                  ),
                                  child: _scanner.isProcessing
                                      ? const Padding(
                                          padding: EdgeInsets.all(18),
                                          child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.primary),
                                        )
                                      : const Icon(Icons.camera_alt, color: Colors.black87, size: 30),
                                ),
                              );
                            },
                          ),
                        ),

                        // Done / Finalize Batch Button
                        if (_scanner.scannedPages.isNotEmpty)
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: const CircleBorder(),
                              padding: const EdgeInsets.all(14),
                            ),
                            onPressed: _finalizeScan,
                            child: const Icon(Icons.check_rounded, color: Colors.white, size: 28),
                          )
                        else
                          const SizedBox(width: 48),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraViewport() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Camera simulation viewport background
        Container(
          color: const Color(0xFF12141A),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.document_scanner_rounded, size: 64, color: Colors.white.withValues(alpha: 0.2)),
                const SizedBox(height: 12),
                Text(
                  'Position document within frame',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 13),
                ),
              ],
            ),
          ),
        ),

        // Animated Document Edge Detection Box
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 80),
          child: AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.secondary.withValues(alpha: 0.5 + 0.4 * _pulseController.value),
                    width: 2,
                  ),
                ),
                child: Stack(
                  children: [
                    // Corner target markers
                    _buildCornerMarker(top: 0, left: 0),
                    _buildCornerMarker(top: 0, right: 0),
                    _buildCornerMarker(bottom: 0, left: 0),
                    _buildCornerMarker(bottom: 0, right: 0),

                    // Laser Scanning line animation
                    Positioned(
                      top: (MediaQuery.of(context).size.height * 0.45) * _pulseController.value,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              AppColors.secondaryLight.withValues(alpha: 0.8),
                              Colors.transparent,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.secondary.withValues(alpha: 0.6),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCornerMarker({double? top, double? bottom, double? left, double? right}) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          border: Border(
            top: top != null ? const BorderSide(color: AppColors.secondaryLight, width: 4) : BorderSide.none,
            bottom: bottom != null ? const BorderSide(color: AppColors.secondaryLight, width: 4) : BorderSide.none,
            left: left != null ? const BorderSide(color: AppColors.secondaryLight, width: 4) : BorderSide.none,
            right: right != null ? const BorderSide(color: AppColors.secondaryLight, width: 4) : BorderSide.none,
          ),
        ),
      ),
    );
  }
}
