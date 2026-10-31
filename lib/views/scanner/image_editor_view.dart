import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../controllers/scanner_controller.dart';
import '../../models/scan_page_model.dart';
import '../../utils/app_colors.dart';

class ImageEditorView extends StatefulWidget {
  const ImageEditorView({super.key});

  @override
  State<ImageEditorView> createState() => _ImageEditorViewState();
}

class _ImageEditorViewState extends State<ImageEditorView> {
  final ScannerController _scanner = ScannerController();

  @override
  void initState() {
    super.initState();
    _scanner.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _scanner.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  void _applyFilter(PageFilterMode mode) async {
    await _scanner.applyFilterToCurrentPage(mode);
  }

  void _rotatePage() async {
    await _scanner.rotateCurrentPage();
  }

  void _deleteCurrentPage() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Delete Page?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text(
          'Are you sure you want to remove this page from the document?',
          style: TextStyle(color: AppColors.darkTextSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              Navigator.pop(context);
              _scanner.removeCurrentPage();
              if (_scanner.scannedPages.isEmpty) {
                Navigator.pop(context);
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = _scanner.currentPage;

    if (page == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF141926),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Edit Page'),
        ),
        body: const Center(
          child: Text('No page selected.', style: TextStyle(color: Colors.white70)),
        ),
      );
    }

    final currentIndex = _scanner.currentPageIndex;
    final totalPages = _scanner.pageCount;

    return Scaffold(
      backgroundColor: const Color(0xFF131826),
      appBar: AppBar(
        backgroundColor: const Color(0xFF131826),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Page ${currentIndex + 1} of $totalPages',
          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.rotate_right_rounded, color: AppColors.primaryLight, size: 24),
            tooltip: 'Rotate 90°',
            onPressed: _scanner.isProcessing ? null : _rotatePage,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 24),
            tooltip: 'Delete Page',
            onPressed: _deleteCurrentPage,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // 1. Top Hint Pill
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.pinch_rounded, size: 14, color: AppColors.primaryLight),
                  SizedBox(width: 6),
                  Text(
                    'Pinch to zoom • High Contrast Canvas',
                    style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),

          // 2. High-Visibility Document Studio Canvas
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Hero(
                  tag: 'page_${page.id}',
                  child: Container(
                    constraints: const BoxConstraints(maxHeight: 520, maxWidth: 380),
                    decoration: BoxDecoration(
                      color: Colors.white, // Crisp white paper sheet backing
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.55),
                          blurRadius: 24,
                          spreadRadius: 2,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: _scanner.isProcessing
                          ? Container(
                              color: const Color(0xFF1E2638),
                              child: const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircularProgressIndicator(color: AppColors.primary),
                                    SizedBox(height: 12),
                                    Text(
                                      'Applying filter...',
                                      style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : InteractiveViewer(
                              minScale: 0.8,
                              maxScale: 4.5,
                              child: Container(
                                color: Colors.white,
                                alignment: Alignment.center,
                                child: _buildPageImage(page),
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 3. Multi-page Navigation Bar
          if (totalPages > 1)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF1A2133),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.darkBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 16),
                    onPressed: currentIndex > 0
                        ? () => _scanner.setCurrentPageIndex(currentIndex - 1)
                        : null,
                  ),
                  Text(
                    'Page ${currentIndex + 1} of $totalPages',
                    style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
                    onPressed: currentIndex < totalPages - 1
                        ? () => _scanner.setCurrentPageIndex(currentIndex + 1)
                        : null,
                  ),
                ],
              ),
            ),

          // 4. Filter Controls (High-Visibility Glass Panel)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF182030),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(top: BorderSide(color: AppColors.primary.withValues(alpha: 0.25))),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Enhance & Image Filters',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _FilterTab(
                        label: 'Original',
                        icon: Icons.image_outlined,
                        isSelected: page.filterMode == PageFilterMode.original,
                        onTap: () => _applyFilter(PageFilterMode.original),
                      ),
                      const SizedBox(width: 8),
                      _FilterTab(
                        label: 'Magic Color',
                        icon: Icons.auto_fix_high_rounded,
                        isSelected: page.filterMode == PageFilterMode.magicColor,
                        badge: 'AI',
                        onTap: () => _applyFilter(PageFilterMode.magicColor),
                      ),
                      const SizedBox(width: 8),
                      _FilterTab(
                        label: 'B&W Text',
                        icon: Icons.contrast_rounded,
                        isSelected: page.filterMode == PageFilterMode.blackAndWhite,
                        onTap: () => _applyFilter(PageFilterMode.blackAndWhite),
                      ),
                      const SizedBox(width: 8),
                      _FilterTab(
                        label: 'Grayscale',
                        icon: Icons.filter_b_and_w_rounded,
                        isSelected: page.filterMode == PageFilterMode.grayscale,
                        onTap: () => _applyFilter(PageFilterMode.grayscale),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 2,
                    ),
                    child: const Text('Save Changes', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageImage(ScanPageModel page) {
    if (page.memoryBytes != null && page.memoryBytes!.isNotEmpty) {
      return Image.memory(
        page.memoryBytes!,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      );
    }
    if (!kIsWeb && page.effectiveImagePath.isNotEmpty && File(page.effectiveImagePath).existsSync()) {
      return Image.file(
        File(page.effectiveImagePath),
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      );
    }
    if (page.extractedText?.trim().isNotEmpty == true) {
      return Container(
        color: Colors.white,
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Text(
            page.extractedText!,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Color(0xFF000000),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(24),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_not_supported_outlined, size: 48, color: Colors.black38),
            SizedBox(height: 12),
            Text(
              'No image preview available',
              style: TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final String? badge;
  final VoidCallback onTap;

  const _FilterTab({
    required this.label,
    required this.icon,
    required this.isSelected,
    this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withValues(alpha: 0.25) : const Color(0xFF1E2638),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primaryLight : AppColors.darkBorder,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: isSelected ? AppColors.primaryLight : AppColors.darkTextSecondary,
                  ),
                  if (badge != null)
                    Positioned(
                      top: -6,
                      right: -12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.secondary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badge!,
                          style: const TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.darkTextMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
