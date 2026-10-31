import 'package:flutter/material.dart';
import '../../controllers/document_controller.dart';
import '../../controllers/scanner_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../models/document_model.dart';
import '../../utils/app_colors.dart';
import '../history/history_search_view.dart';
import '../ocr/ocr_editor_view.dart';
import '../pdf_creator/pdf_preview_view.dart';
import '../scanner/scanner_view.dart';
import '../settings/settings_view.dart';
import 'ai_workbench_view.dart';
import 'ask_questions_view.dart';
import 'rewrite_view.dart';
import 'summarize_view.dart';
import 'translate_view.dart';

class AllToolsView extends StatefulWidget {
  const AllToolsView({super.key});

  @override
  State<AllToolsView> createState() => _AllToolsViewState();
}

class _AllToolsViewState extends State<AllToolsView> {
  final DocumentController _docController = DocumentController();
  final ScannerController _scannerController = ScannerController();
  final SettingsController _settingsController = SettingsController();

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

  Future<void> _handleToolNavigation(String toolType) async {
    if (toolType == 'scan_native') {
      final pictures = await _scannerController.scanWithCunningScanner();
      if (pictures != null && pictures.isNotEmpty && mounted) {
        final newDoc = await _scannerController.saveAsDocument();
        if (newDoc != null && mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => OCREditorView(document: newDoc)),
          );
          return;
        }
      }
      if (mounted) {
        _scannerController.resetScanSession();
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const ScannerView()),
        );
      }
      return;
    }

    if (toolType == 'gallery_import') {
      final count = await _scannerController.importFromGallery(allowMultiple: true);
      if (count > 0 && mounted) {
        final newDoc = await _scannerController.saveAsDocument();
        if (newDoc != null && mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => OCREditorView(document: newDoc)),
          );
        }
      }
      return;
    }

    if (toolType == 'history') {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => const HistorySearchView()),
      );
      return;
    }

    if (_docController.documents.isEmpty) {
      _showDocumentRequiredSheet(toolType);
      return;
    }

    final doc = _docController.documents.first;
    _openToolWithDoc(toolType, doc);
  }

  void _openToolWithDoc(String toolType, DocumentModel doc) {
    switch (toolType) {
      case 'summarize':
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => SummarizeView(document: doc)),
        );
        break;
      case 'translate':
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => TranslateView(document: doc)),
        );
        break;
      case 'rewrite':
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => RewriteView(document: doc)),
        );
        break;
      case 'ask_question':
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => AskQuestionsView(document: doc)),
        );
        break;
      case 'ocr_editor':
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => OCREditorView(document: doc)),
        );
        break;
      case 'pdf_creator':
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => PDFPreviewView(document: doc)),
        );
        break;
      case 'workbench':
      default:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => AIWorkbenchView(document: doc, initialTabIndex: 0),
          ),
        );
        break;
    }
  }

  void _showDocumentRequiredSheet(String toolType) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF161B2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Scan Document First',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
              ),
              const SizedBox(height: 8),
              const Text(
                'To use this tool, scan a document with your camera or select an image from your gallery.',
                style: TextStyle(fontSize: 13, color: AppColors.darkTextMuted),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () async {
                  Navigator.pop(ctx);
                  final pictures = await _scannerController.scanWithCunningScanner();
                  if (pictures != null && pictures.isNotEmpty && mounted) {
                    final newDoc = await _scannerController.saveAsDocument();
                    if (newDoc != null && mounted) {
                      _openToolWithDoc(toolType, newDoc);
                      return;
                    }
                  }
                  if (mounted) {
                    _scannerController.resetScanSession();
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const ScannerView()),
                    );
                  }
                },
                icon: const Icon(Icons.camera_alt_rounded, color: Colors.white),
                label: const Text('Scan with Camera', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.darkBorder),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () async {
                  Navigator.pop(ctx);
                  final count = await _scannerController.importFromGallery(allowMultiple: true);
                  if (count > 0 && mounted) {
                    final newDoc = await _scannerController.saveAsDocument();
                    if (newDoc != null && mounted) {
                      _openToolWithDoc(toolType, newDoc);
                    }
                  }
                },
                icon: const Icon(Icons.photo_library_outlined, color: Colors.white70),
                label: const Text('Import from Gallery', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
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
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: IconButton(
            icon: const Icon(Icons.history_rounded, color: Colors.white70, size: 22),
            tooltip: 'History',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const HistorySearchView()),
              );
            },
          ),
        ),
        title: const Text(
          'All Tools',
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
              Icons.workspace_premium_rounded,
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
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Hero AI Productivity Studio Card
              _buildHeroStudioCard(),
              const SizedBox(height: 24),

              // 2. Section 1: AI Tools (Matching second screen suite)
              _buildSectionHeader(
                title: 'AI TOOLS',
                subtitle: 'Summarize, translate, rewrite & analyze with AI',
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.05,
                children: [
                  _buildToolCard(
                    title: 'Summarize',
                    icon: Icons.format_list_bulleted_rounded,
                    iconColor: const Color(0xFF10B981),
                    onTap: () => _handleToolNavigation('summarize'),
                  ),
                  _buildToolCard(
                    title: 'Translate',
                    icon: Icons.g_translate_rounded,
                    iconColor: const Color(0xFF38BDF8),
                    onTap: () => _handleToolNavigation('translate'),
                  ),
                  _buildToolCard(
                    title: 'Rewrite',
                    icon: Icons.edit_note_rounded,
                    iconColor: const Color(0xFFF97316),
                    onTap: () => _handleToolNavigation('rewrite'),
                  ),
                  _buildToolCard(
                    title: 'Ask Question',
                    icon: Icons.chat_bubble_outline_rounded,
                    iconColor: const Color(0xFF38BDF8),
                    onTap: () => _handleToolNavigation('ask_question'),
                  ),
                  _buildToolCard(
                    title: 'Extracted Text',
                    icon: Icons.text_snippet_rounded,
                    iconColor: const Color(0xFF8B5CF6),
                    onTap: () => _handleToolNavigation('ocr_editor'),
                  ),
                  _buildToolCard(
                    title: 'AI Workbench',
                    icon: Icons.auto_awesome_rounded,
                    iconColor: const Color(0xFFEC4899),
                    onTap: () => _handleToolNavigation('workbench'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 3. Section 2: Scanner & PDF Tools
              _buildSectionHeader(
                title: 'SCANNER & PDF UTILITIES',
                subtitle: 'Scan documents, convert to PDF, and import images',
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.45,
                children: [
                  _buildWideUtilityCard(
                    title: 'Scan Document',
                    subtitle: 'Auto edge detection',
                    icon: Icons.camera_alt_rounded,
                    iconColor: const Color(0xFF6366F1),
                    badge: 'NATIVE',
                    onTap: () => _handleToolNavigation('scan_native'),
                  ),
                  _buildWideUtilityCard(
                    title: 'Create PDF',
                    subtitle: 'Export & print preview',
                    icon: Icons.picture_as_pdf_rounded,
                    iconColor: const Color(0xFFEF4444),
                    badge: 'HQ',
                    onTap: () => _handleToolNavigation('pdf_creator'),
                  ),
                  _buildWideUtilityCard(
                    title: 'Import Gallery',
                    subtitle: 'Batch select images',
                    icon: Icons.photo_library_rounded,
                    iconColor: const Color(0xFF06B6D4),
                    onTap: () => _handleToolNavigation('gallery_import'),
                  ),
                  _buildWideUtilityCard(
                    title: 'History & Search',
                    subtitle: 'Saved documents',
                    icon: Icons.manage_search_rounded,
                    iconColor: const Color(0xFF10B981),
                    onTap: () => _handleToolNavigation('history'),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroStudioCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1E1B4B),
            Color(0xFF172554),
            Color(0xFF0F172A),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.35), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6D5FFD).withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.4)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome, color: Color(0xFF38BDF8), size: 13),
                    SizedBox(width: 5),
                    Text(
                      'AI PRODUCTIVITY STUDIO',
                      style: TextStyle(
                        color: Color(0xFF38BDF8),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.bolt_rounded, color: Colors.amber, size: 20),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Smart Document Assistant',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Summarize, translate, rephrase, and ask questions about your scanned documents in real time.',
            style: TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 13,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _handleToolNavigation('workbench'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6D5FFD),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.rocket_launch_rounded, size: 16),
                  label: const Text(
                    'Open AI Studio',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: () => _handleToolNavigation('ocr_editor'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF334155)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Extracted Text',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({required String title, required String subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
                color: AppColors.darkTextMuted,
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.darkTextMuted, size: 18),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 11.5,
            color: Color(0xFF64748B),
          ),
        ),
      ],
    );
  }

  Widget _buildToolCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF121629),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF1E2640)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWideUtilityCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    String? badge,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF121629),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF1E2640)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        color: iconColor,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
