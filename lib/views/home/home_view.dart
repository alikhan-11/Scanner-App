import 'package:flutter/material.dart';
import '../../controllers/document_controller.dart';
import '../../controllers/scanner_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../utils/app_colors.dart';
import '../history/history_search_view.dart';
import '../ocr/ocr_editor_view.dart';
import '../scanner/scanner_view.dart';
import '../settings/settings_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final DocumentController _docController = DocumentController();
  final ScannerController _scannerController = ScannerController();
  final SettingsController _settingsController = SettingsController();

  int _selectedModeIndex = 0; // 0: Photo, 1: Gallery, 2: Batch

  @override
  void initState() {
    super.initState();
    _docController.addListener(_onStateChange);
    _settingsController.addListener(_onStateChange);
  }

  @override
  void dispose() {
    _docController.removeListener(_onStateChange);
    _settingsController.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  Future<void> _handleScanAction() async {
    // 1. Trigger cunning_document_scanner native scanning
    final pictures = await _scannerController.scanWithCunningScanner();
    if (pictures != null && pictures.isNotEmpty && mounted) {
      final doc = await _scannerController.saveAsDocument();
      if (doc != null && mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => OCREditorView(document: doc)),
        );
        return;
      }
    }

    // 2. If native scanner was dismissed or in emulator/desktop, open camera scanner view
    if (mounted) {
      _scannerController.resetScanSession();
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => const ScannerView()),
      );
    }
  }

  Future<void> _handleGalleryImport() async {
    final count = await _scannerController.importFromGallery(allowMultiple: _selectedModeIndex == 2);
    if (count > 0 && mounted) {
      final doc = await _scannerController.saveAsDocument();
      if (doc != null && mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => OCREditorView(document: doc)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPremium = _settingsController.isPremium;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 24),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const HistorySearchView()),
            );
          },
        ),
        title: const Text(
          'AI Scanner',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.safety_check,
              color: isPremium ? Colors.amber : Colors.amber.shade300,
              size: 24,
            ),
            tooltip: 'VIP Membership',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SettingsView()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 4),
              // 1. Headline Titles Matching Screenshot 1
              const Text(
                'Scan Anything',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 4),
              ShaderMask(
                shaderCallback: (bounds) => AppColors.aiTextGradient.createShader(bounds),
                child: const Text(
                  'Convert to PDF & AI Productivity Suite',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 2. High-Tech Document Viewfinder Card with 4 Circular Blue Grab Handles
              Expanded(
                child: _buildScannerViewfinderCard(context),
              ),
              const SizedBox(height: 20),

              // 3. 3 Mode Selector Pills: [📷 Photo] | [🖼️ Gallery] | [📄 Batch]
              _buildModePillSelector(),
              const SizedBox(height: 18),

              // 4. Primary Big Glowing Button: [ 📷 Scan Document ]
              _buildScanDocumentButton(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScannerViewfinderCard(BuildContext context) {
    return GestureDetector(
      onTap: _handleScanAction,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF161B2E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.darkBorder, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Dark wooden desk simulation background
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 0.85,
                      colors: [Color(0xFF282F48), Color(0xFF0F1322)],
                    ),
                  ),
                ),
              ),
            ),

            // White Document Paper Simulation
            Container(
              width: 175,
              height: 220,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text(
                      'AGREEMENT',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildDocLine(widthFraction: 0.95),
                  const SizedBox(height: 4),
                  _buildDocLine(widthFraction: 0.85),
                  const SizedBox(height: 4),
                  _buildDocLine(widthFraction: 0.90),
                  const SizedBox(height: 8),
                  _buildDocLine(widthFraction: 0.70),
                  const SizedBox(height: 4),
                  _buildDocLine(widthFraction: 0.95),
                  const SizedBox(height: 4),
                  _buildDocLine(widthFraction: 0.80),
                  const SizedBox(height: 8),
                  _buildDocLine(widthFraction: 0.60),
                  const SizedBox(height: 4),
                  _buildDocLine(widthFraction: 0.90),
                  const SizedBox(height: 4),
                  _buildDocLine(widthFraction: 0.75),
                  const Spacer(),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Container(
                      width: 40,
                      height: 1,
                      color: Colors.black38,
                    ),
                  ),
                ],
              ),
            ),

            // Glowing Blue Laser Perspective Frame
            Positioned(
              top: 24,
              bottom: 24,
              left: 32,
              right: 32,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFF38BDF8).withValues(alpha: 0.85),
                    width: 2,
                  ),
                ),
              ),
            ),

            // 4 Circular Glowing Blue Handles at Corners
            _buildHandle(top: 20, left: 28),
            _buildHandle(top: 20, right: 28),
            _buildHandle(bottom: 20, left: 28),
            _buildHandle(bottom: 20, right: 28),
          ],
        ),
      ),
    );
  }

  Widget _buildDocLine({required double widthFraction}) {
    return FractionallySizedBox(
      widthFactor: widthFraction,
      child: Container(
        height: 3,
        decoration: BoxDecoration(
          color: Colors.grey.shade400,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildHandle({double? top, double? bottom, double? left, double? right}) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: const Color(0xFF38BDF8),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF38BDF8).withValues(alpha: 0.8),
              blurRadius: 8,
              spreadRadius: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModePillSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildModePill(index: 0, label: 'Photo', icon: Icons.camera_alt_outlined),
        const SizedBox(width: 10),
        _buildModePill(index: 1, label: 'Gallery', icon: Icons.photo_library_outlined),
        const SizedBox(width: 10),
        _buildModePill(index: 2, label: 'Batch', icon: Icons.copy_rounded),
      ],
    );
  }

  Widget _buildModePill({required int index, required String label, required IconData icon}) {
    final isSelected = _selectedModeIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedModeIndex = index);
        if (index == 1 || index == 2) {
          _handleGalleryImport();
        } else {
          _handleScanAction();
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1E2640) : const Color(0xFF121629),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF38BDF8) : AppColors.darkBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? const Color(0xFF38BDF8) : AppColors.darkTextMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : AppColors.darkTextMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScanDocumentButton() {
    return Container(
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6D5FFD).withValues(alpha: 0.45),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          onTap: _handleScanAction,
          borderRadius: BorderRadius.circular(28),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.camera_alt_rounded, color: Colors.white, size: 22),
              SizedBox(width: 10),
              Text(
                'Scan Document',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
