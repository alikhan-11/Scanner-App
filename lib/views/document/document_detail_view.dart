import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../controllers/document_controller.dart';
import '../../models/document_model.dart';
import '../../models/scan_page_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';
import '../components/glass_card.dart';
import '../ocr/ocr_editor_view.dart';
import '../pdf_creator/pdf_preview_view.dart';

class DocumentDetailView extends StatefulWidget {
  final DocumentModel document;

  const DocumentDetailView({super.key, required this.document});

  @override
  State<DocumentDetailView> createState() => _DocumentDetailViewState();
}

class _DocumentDetailViewState extends State<DocumentDetailView> {
  final DocumentController _docController = DocumentController();
  late DocumentModel _document;
  int _selectedPageIndex = 0;

  @override
  void initState() {
    super.initState();
    _document = widget.document;
    _docController.addListener(_onStateChange);
  }

  @override
  void dispose() {
    _docController.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) {
      final updated = _docController.documents.firstWhere(
        (d) => d.id == _document.id,
        orElse: () => _document,
      );
      setState(() {
        _document = updated;
      });
    }
  }

  void _renameDocument() {
    final textController = TextEditingController(text: _document.title);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Rename Document',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: textController,
          autofocus: true,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          cursorColor: AppColors.primaryLight,
          decoration: const InputDecoration(
            hintText: 'Enter document name',
            hintStyle: TextStyle(color: AppColors.darkTextMuted),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (textController.text.trim().isNotEmpty) {
                Navigator.pop(context);
                await _docController.renameDocument(_document.id, textController.text.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _deleteDocument() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Document?'),
        content: Text('Are you sure you want to delete "${_document.title}"? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              final nav = Navigator.of(context);
              nav.pop();
              await _docController.deleteDocument(_document.id);
              if (mounted) nav.pop();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _openOcrEditor() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => OCREditorView(document: _document),
      ),
    );
  }

  void _openPdfPreview() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PDFPreviewView(document: _document),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _document.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _document.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
              color: _document.isFavorite ? Colors.amber : null,
            ),
            tooltip: 'Favorite',
            onPressed: () => _docController.toggleFavorite(_document.id),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Rename',
            onPressed: _renameDocument,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
            tooltip: 'Delete',
            onPressed: _deleteDocument,
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Multi-Page Carousel / Main Page Display
            // 1. Multi-Page Carousel / Main Page Display (High Visibility & Contrast)
            if (_document.pages.isNotEmpty) ...[
              Container(
                height: 330,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: const Color(0xFF0F1420),
                  border: Border.all(
                    color: const Color(0xFF1E293B),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(19),
                  child: PageView.builder(
                    itemCount: _document.pages.length,
                    onPageChanged: (idx) => setState(() => _selectedPageIndex = idx),
                    itemBuilder: (context, idx) {
                      final page = _document.pages[idx];
                      return Center(
                        child: Container(
                          margin: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white, // Crisp pure white paper sheet
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(11),
                            child: _buildDocumentPageView(page),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Page indicator dots
              if (_document.pages.length > 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _document.pages.length,
                    (i) => Container(
                      width: i == _selectedPageIndex ? 18 : 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: i == _selectedPageIndex ? AppColors.primary : AppColors.darkBorder,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 18),

            // 2. Document Meta Info Card
            GlassCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MetaItem(
                    label: 'Pages',
                    value: '${_document.pageCount}',
                    icon: Icons.pages_rounded,
                  ),
                  _MetaDivider(),
                  _MetaItem(
                    label: 'Created',
                    value: Helpers.formatDateShort(_document.createdAt),
                    icon: Icons.calendar_today_rounded,
                  ),
                  _MetaDivider(),
                  _MetaItem(
                    label: 'Format',
                    value: 'PDF & Scan',
                    icon: Icons.picture_as_pdf_rounded,
                    valueColor: const Color(0xFF38BDF8),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 3. Primary Document Actions (Realistic Scanner Experience - Zero AI Tools)
            const Text(
              'Document Actions',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),

            // Main Primary Action: Export & Share PDF
            GestureDetector(
              onTap: _openPdfPreview,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFEF4444).withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.picture_as_pdf_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Export & Share PDF',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Save to storage, print, or share via WhatsApp/Email',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 16),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Secondary Action: Edit Document & Pages
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              borderRadius: 16,
              onTap: _openOcrEditor,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF38BDF8).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.edit_note_rounded, color: Color(0xFF38BDF8), size: 24),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Edit Scanned Content',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Modify text, copy content, or review document pages',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.darkTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Colors.white38, size: 22),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Share Document Text Action
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              borderRadius: 16,
              onTap: () {
                final shareContent = _document.ocrFullText?.trim().isNotEmpty == true
                    ? _document.ocrFullText!
                    : _document.title;
                Helpers.shareText(shareContent, subject: _document.title);
              },
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.share_rounded, color: Color(0xFF10B981), size: 24),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Share Document Text',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Quick share extracted text to clipboard or apps',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.darkTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Colors.white38, size: 22),
                ],
              ),
            ),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentPageView(ScanPageModel page) {
    if (page.memoryBytes != null && page.memoryBytes!.isNotEmpty) {
      return Image.memory(page.memoryBytes!, fit: BoxFit.contain);
    }
    if (!kIsWeb && page.effectiveImagePath.isNotEmpty && File(page.effectiveImagePath).existsSync()) {
      return Image.file(File(page.effectiveImagePath), fit: BoxFit.contain);
    }
    final displayText = page.extractedText?.trim().isNotEmpty == true
        ? page.extractedText!
        : (_document.ocrFullText?.trim().isNotEmpty == true
            ? _document.ocrFullText!
            : 'No text content available for this page.');

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(18),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                _document.title.toUpperCase(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.1,
                  color: Color(0xFF000000),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Divider(color: Color(0xFFE2E8F0), thickness: 1),
            const SizedBox(height: 8),
            Text(
              displayText,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.5,
                color: Color(0xFF000000), // Solid black text
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;

  const _MetaItem({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Icon(icon, size: 16, color: AppColors.primaryLight),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: valueColor ?? (isDark ? Colors.white : AppColors.lightTextPrimary),
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
          ),
        ),
      ],
    );
  }
}

class _MetaDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
    );
  }
}
