import 'package:flutter/material.dart';
import '../../controllers/settings_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../components/glass_card.dart';
import '../onboarding/onboarding_view.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final SettingsController _settingsController = SettingsController();

  @override
  void initState() {
    super.initState();
    _settingsController.addListener(_onStateChange);
  }

  @override
  void dispose() {
    _settingsController.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.security_rounded, color: AppColors.primaryLight, size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text('Privacy & Security', style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '1. Offline-First Privacy',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
              ),
              SizedBox(height: 4),
              Text(
                'All scanned images and documents are stored strictly on your local device. On-device Google ML Kit OCR extracts text without connecting to any external servers.',
                style: TextStyle(fontSize: 12, height: 1.4, color: AppColors.darkTextSecondary),
              ),
              SizedBox(height: 12),
              Text(
                '2. AI Processing Transparency',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
              ),
              SizedBox(height: 4),
              Text(
                'When you request an AI Summary, Translation, Rewrite, or Q&A, only the extracted text of the document is securely transmitted via TLS encryption to the AI API endpoint.',
                style: TextStyle(fontSize: 12, height: 1.4, color: AppColors.darkTextSecondary),
              ),
              SizedBox(height: 12),

            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _clearCache() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Reset All Data & Cache?', style: TextStyle(color: Colors.white, fontSize: 16)),
        content: const Text(
          'This will reset your settings, delete all local documents and clear temporary caches.',
          style: TextStyle(color: AppColors.darkTextSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              final nav = Navigator.of(context);
              final messenger = ScaffoldMessenger.of(context);
              nav.pop();
              await _settingsController.clearAllData();
              messenger.showSnackBar(
                const SnackBar(
                  content: Text('All app data and cache cleared successfully.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Reset All', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: AppColors.error, size: 22),
            SizedBox(width: 8),
            Text('Log Out?', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          'Are you sure you want to log out from this session?',
          style: TextStyle(color: AppColors.darkTextSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Logged out successfully.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Profile & Settings',
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          children: [
            // 1. Privacy & Data Control Section
            const Text(
              'Privacy & Storage Controls',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),

            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF8B5CF6).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFF8B5CF6), size: 20),
                    ),
                    title: const Text(
                      'App Tour & Onboarding Guide',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                    subtitle: const Text(
                      'View feature guide and tutorial slides',
                      style: TextStyle(fontSize: 11, color: AppColors.darkTextMuted),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.darkTextMuted),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const OnboardingView()),
                      );
                    },
                  ),
                  const Divider(height: 8, color: AppColors.darkBorder),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.shield_rounded, color: AppColors.primaryLight, size: 20),
                    ),
                    title: const Text(
                      'Privacy & Security Policy',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                    subtitle: const Text(
                      'On-device storage & compliance rules',
                      style: TextStyle(fontSize: 11, color: AppColors.darkTextMuted),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.darkTextMuted),
                    onTap: _showPrivacyPolicy,
                  ),
                  const Divider(height: 8, color: AppColors.darkBorder),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.delete_sweep_rounded, color: AppColors.error, size: 20),
                    ),
                    title: const Text(
                      'Clear Cache & Reset App Data',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.error),
                    ),
                    subtitle: const Text(
                      'Free local memory and cache files',
                      style: TextStyle(fontSize: 11, color: AppColors.darkTextMuted),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.darkTextMuted),
                    onTap: _clearCache,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // 3. Premium Logout Button
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.error.withValues(alpha: 0.25),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _showLogoutDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDC2626),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout_rounded, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Log Out',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 36),

            // 4. App Version Footer
            Center(
              child: Text(
                '${AppConstants.appName} v${AppConstants.appVersion}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.darkTextMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
