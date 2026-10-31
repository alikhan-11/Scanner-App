import 'package:flutter/material.dart';
import '../../controllers/ocr_controller.dart';
import '../../models/document_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../utils/helpers.dart';
import '../ai_tools/ai_workbench_view.dart';
import '../ai_tools/summarize_view.dart';
import '../ai_tools/translate_view.dart';
import '../ai_tools/rewrite_view.dart';
import '../ai_tools/ask_questions_view.dart';
import '../pdf_creator/pdf_preview_view.dart';

class OCREditorView extends StatefulWidget {
  final DocumentModel document;

  const OCREditorView({super.key, required this.document});

  @override
  State<OCREditorView> createState() => _OCREditorViewState();
}

class _OCREditorViewState extends State<OCREditorView> {
  final OCRController _ocrController = OCRController();
  late TextEditingController _textController;
  bool _isEditing = false;
  String _selectedLanguage = 'English';

  @override
  void initState() {
    super.initState();
    final initialText = widget.document.ocrFullText ?? '';
    _textController = TextEditingController(text: initialText);
    _ocrController.setEditableText(initialText);
    _ocrController.addListener(_onStateChange);

    if (widget.document.pages.isNotEmpty &&
        (widget.document.ocrFullText == null || widget.document.ocrFullText!.trim().isEmpty)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _ocrController.extractTextFromDocument(widget.document);
      });
    }
  }

  @override
  void dispose() {
    _ocrController.removeListener(_onStateChange);
    _textController.dispose();
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) {
      if (!_isEditing && _textController.text != _ocrController.editableText) {
        _textController.text = _ocrController.editableText;
      }
      setState(() {});
    }
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
      if (!_isEditing) {
        _ocrController.setEditableText(_textController.text);
        _ocrController.saveEditedTextToDocument(widget.document);
        Helpers.showSnackBar(context, 'Changes saved successfully', isSuccess: true);
      }
    });
  }

  void _copyText() {
    if (_textController.text.trim().isNotEmpty) {
      Helpers.copyToClipboard(context, _textController.text, message: 'Extracted text copied!');
    }
  }

  void _shareText() {
    if (_textController.text.trim().isNotEmpty) {
      Helpers.shareText(_textController.text, subject: 'Extracted Text - ${widget.document.title}');
    }
  }

  void _showLanguageSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF161B2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Document Language',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: AppConstants.supportedLanguages.keys.map((lang) {
                    final isSelected = _selectedLanguage == lang;
                    return ChoiceChip(
                      label: Text(lang),
                      selected: isSelected,
                      selectedColor: const Color(0xFF38BDF8),
                      backgroundColor: const Color(0xFF1E2640),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.black : Colors.white,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedLanguage = lang);
                          Navigator.pop(context);
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openTool(int toolIndex) {
    final currentText = _textController.text.trim();
    _ocrController.setEditableText(currentText);
    widget.document.ocrFullText = currentText;
    _ocrController.saveEditedTextToDocument(widget.document);
    final activeDoc = widget.document.copyWith(ocrFullText: currentText);

    switch (toolIndex) {
      case 0:
        // Summarize
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => SummarizeView(document: activeDoc)),
        );
        break;
      case 1:
        // Translate
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => TranslateView(document: activeDoc)),
        );
        break;
      case 2:
        // Rewrite
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => RewriteView(document: activeDoc)),
        );
        break;
      case 3:
        // Ask Question
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => AskQuestionsView(document: activeDoc)),
        );
        break;
      case 4:
        // Create PDF
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => PDFPreviewView(document: activeDoc)),
        );
        break;
      case 5:
        // AI Studio / Workbench
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => AIWorkbenchView(document: activeDoc, initialTabIndex: 0),
          ),
        );
        break;
    }
  }

  String _getDocumentHeading() {
    final title = widget.document.title.trim();
    if (title.isNotEmpty) {
      return title.toUpperCase();
    }
    return 'EXTRACTED TEXT';
  }

  void _clearText() {
    setState(() {
      _textController.clear();
    });
  }

  void _resetText() {
    setState(() {
      final initial = widget.document.ocrFullText ?? '';
      _textController.text = initial;
    });
  }

  @override
  Widget build(BuildContext context) {
    final charCount = _textController.text.length;
    final wordCount = _textController.text.trim().isEmpty ? 0 : _textController.text.trim().split(RegExp(r'\s+')).length;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditing
              ? 'Editing Document'
              : (widget.document.title.trim().isNotEmpty && !widget.document.title.toLowerCase().startsWith('agreement')
                  ? widget.document.title
                  : 'Scanned Document'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: _toggleEdit,
            icon: Icon(
              _isEditing ? Icons.check_circle_rounded : Icons.edit_note_rounded,
              color: _isEditing ? const Color(0xFF10B981) : const Color(0xFF38BDF8),
              size: 20,
            ),
            label: Text(
              _isEditing ? 'Save' : 'Edit',
              style: TextStyle(
                color: _isEditing ? const Color(0xFF10B981) : const Color(0xFF38BDF8),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Primary Action Banner: Create PDF & AI Tools
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _openTool(4), // Create PDF
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFEF4444).withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.picture_as_pdf_rounded, color: Colors.white, size: 19),
                            SizedBox(width: 8),
                            Text(
                              'Create PDF',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _openTool(5),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 19),
                            SizedBox(width: 8),
                            Text(
                              'AI Tools',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // 1. Language Tag Pill + Editing Mode Indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: _showLanguageSelector,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161B2E),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF2A3352)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _selectedLanguage,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white54, size: 16),
                        ],
                      ),
                    ),
                  ),
                  if (_isEditing)
                    Row(
                      children: [
                        InkWell(
                          onTap: _resetText,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E2640),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.darkBorder),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.restore_rounded, size: 13, color: Colors.white70),
                                SizedBox(width: 4),
                                Text('Reset', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: _clearText,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.clear_all_rounded, size: 13, color: AppColors.error),
                                SizedBox(width: 4),
                                Text('Clear', style: TextStyle(color: AppColors.error, fontSize: 11, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // 2. Main Crisp White Document Sheet with Solid Black Text
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFCBD5E1),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        _getDocumentHeading(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                          color: Color(0xFF000000), // Solid black title
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    if (_isEditing)
                      Theme(
                        data: Theme.of(context).copyWith(
                          inputDecorationTheme: const InputDecorationTheme(
                            filled: false,
                            fillColor: Colors.transparent,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedErrorBorder: InputBorder.none,
                          ),
                          textSelectionTheme: const TextSelectionThemeData(
                            cursorColor: Color(0xFF000000),
                            selectionColor: Color(0xFFBAE6FD),
                            selectionHandleColor: Color(0xFF0284C7),
                          ),
                        ),
                        child: TextField(
                          controller: _textController,
                          maxLines: null,
                          autofocus: true,
                          cursorColor: const Color(0xFF000000),
                          cursorWidth: 2.0,
                          cursorRadius: const Radius.circular(1),
                          style: const TextStyle(
                            fontSize: 15.0,
                            height: 1.6,
                            color: Color(0xFF000000), // 100% Solid black text on white paper
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: const InputDecoration(
                            isDense: true,
                            filled: false,
                            fillColor: Colors.transparent,
                            hoverColor: Colors.transparent,
                            focusColor: Colors.transparent,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedErrorBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            hintText: 'Type or edit document text here...',
                            hintStyle: TextStyle(color: Color(0xFF94A3B8)),
                          ),
                        ),
                      )
                    else if (_ocrController.isExtracting)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Column(
                            children: [
                              CircularProgressIndicator(color: AppColors.primary),
                              SizedBox(height: 12),
                              Text(
                                'Extracting text with OCR...',
                                style: TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (_textController.text.trim().isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'No text detected in this document.\nTap "Edit" in top right to type or edit text manually.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.5,
                              color: Color(0xFF64748B),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      )
                    else
                      SelectableText(
                        _textController.text,
                        style: const TextStyle(
                          fontSize: 15.0,
                          height: 1.6,
                          color: Color(0xFF000000), // 100% Solid black readable text
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                    const SizedBox(height: 16),
                    const Divider(color: Color(0xFFE2E8F0), thickness: 1),
                    const SizedBox(height: 8),

                    // Document Card Footer (Word count + Character count + Copy/Share)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$wordCount words • ${charCount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} chars',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              icon: const Icon(Icons.copy_rounded, size: 18, color: Color(0xFF64748B)),
                              tooltip: 'Copy',
                              onPressed: _copyText,
                            ),
                            IconButton(
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              icon: const Icon(Icons.share_outlined, size: 18, color: Color(0xFF64748B)),
                              tooltip: 'Share',
                              onPressed: _shareText,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 3. AI TOOLS Grid Matching Screenshot 2
              GestureDetector(
                onTap: () => _openTool(5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'DOCUMENT & AI TOOLS',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: AppColors.darkTextMuted,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: AppColors.darkTextMuted, size: 20),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // 6 Tool Cards Grid
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.15,
                children: [
                  _buildToolCard(
                    title: 'Create PDF',
                    icon: Icons.picture_as_pdf_rounded,
                    iconColor: const Color(0xFFEF4444),
                    onTap: () => _openTool(4),
                  ),
                  _buildToolCard(
                    title: 'Summarize',
                    icon: Icons.format_list_bulleted_rounded,
                    iconColor: const Color(0xFF10B981),
                    onTap: () => _openTool(0),
                  ),
                  _buildToolCard(
                    title: 'Translate',
                    icon: Icons.g_translate_rounded,
                    iconColor: const Color(0xFF38BDF8),
                    onTap: () => _openTool(1),
                  ),
                  _buildToolCard(
                    title: 'Rewrite',
                    icon: Icons.edit_note_rounded,
                    iconColor: const Color(0xFFF97316),
                    onTap: () => _openTool(2),
                  ),
                  _buildToolCard(
                    title: 'Ask Question',
                    icon: Icons.chat_bubble_outline_rounded,
                    iconColor: const Color(0xFF38BDF8),
                    onTap: () => _openTool(3),
                  ),
                  _buildToolCard(
                    title: 'AI Studio',
                    icon: Icons.auto_awesome_rounded,
                    iconColor: const Color(0xFF8B5CF6),
                    onTap: () => _openTool(5),
                  ),
                ],
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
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
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF121629),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF1E2640)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 5),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
