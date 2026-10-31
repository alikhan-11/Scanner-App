import 'package:flutter/material.dart';
import '../controllers/scanner_controller.dart';
import '../utils/app_colors.dart';
import 'ai_tools/all_tools_view.dart';
import 'home/home_view.dart';
import 'history/history_search_view.dart';
import 'scanner/scanner_view.dart';
import 'ocr/ocr_editor_view.dart';
import 'settings/settings_view.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;
  final ScannerController _scanner = ScannerController();

  Future<void> _onTabTapped(int index) async {
    if (index == 2) {
      // Center Scan Action with cunning_document_scanner
      final pictures = await _scanner.scanWithCunningScanner();
      if (pictures != null && pictures.isNotEmpty && mounted) {
        final doc = await _scanner.saveAsDocument();
        if (doc != null && mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => OCREditorView(document: doc)),
          );
          return;
        }
      }
      if (mounted) {
        _scanner.resetScanSession();
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const ScannerView()),
        );
      }
      return;
    }
    setState(() {
      _currentIndex = index;
    });
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return const HomeView();
      case 1:
        return const HistorySearchView();
      case 3:
        return const AllToolsView();
      case 4:
        return const SettingsView();
      default:
        return const HomeView();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: _buildBody(),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.darkSurface,
          border: Border(
            top: BorderSide(color: AppColors.darkBorder, width: 1),
          ),
        ),
        padding: const EdgeInsets.only(top: 8, bottom: 12),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                index: 0,
                icon: Icons.home_rounded,
                label: 'Home',
              ),
              _buildNavItem(
                index: 1,
                icon: Icons.access_time_rounded,
                label: 'History',
              ),
              // Center Floating Glowing Camera Scan Button
              GestureDetector(
                onTap: () => _onTabTapped(2),
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ),
              _buildNavItem(
                index: 3,
                icon: Icons.grid_view_rounded,
                label: 'Tools',
              ),
              _buildNavItem(
                index: 4,
                icon: Icons.person_outline_rounded,
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _currentIndex == index;

    return InkWell(
      onTap: () => _onTabTapped(index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? AppColors.primaryLight : AppColors.darkTextMuted,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.primaryLight : AppColors.darkTextMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
