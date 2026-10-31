import 'package:flutter/material.dart';
import '../../../controllers/ai_controller.dart';
import '../../../models/document_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/helpers.dart';
import '../../components/glass_card.dart';
import '../../components/gradient_button.dart';

class TranslatorTab extends StatefulWidget {
  final DocumentModel document;

  const TranslatorTab({super.key, required this.document});

  @override
  State<TranslatorTab> createState() => _TranslatorTabState();
}

class _TranslatorTabState extends State<TranslatorTab> {
  final AIController _ai = AIController();
  String _targetLang = 'Spanish';

  @override
  void initState() {
    super.initState();
    _ai.addListener(_onStateChange);
    _ai.loadDocumentState(widget.document);
    _targetLang = _ai.selectedTargetLanguage;
  }

  @override
  void dispose() {
    _ai.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  void _runTranslation() {
    final hasText = (widget.document.ocrFullText != null && widget.document.ocrFullText!.trim().isNotEmpty) ||
        widget.document.pages.any((p) => p.extractedText != null && p.extractedText!.trim().isNotEmpty);
    if (!hasText) {
      Helpers.showSnackBar(context, 'No document text found to translate. Please scan or run OCR first.', isError: true);
      return;
    }
    _ai.translateText(widget.document, targetLanguage: _targetLang);
  }

  void _copyTranslation(String text) {
    Helpers.copyToClipboard(context, text, message: '$_targetLang translation copied!');
  }

  void _shareTranslation(String text) {
    Helpers.shareText(text, subject: 'Translation ($_targetLang) - ${widget.document.title}');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final translation = _ai.currentTranslation;
    final isTranslating = _ai.isTranslating;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Language Selector Card
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.language_rounded, color: AppColors.secondary, size: 22),
                const SizedBox(width: 12),
                const Text(
                  'Translate to:',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _targetLang,
                      isExpanded: true,
                      dropdownColor: isDark ? AppColors.darkSurface : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      items: AppConstants.supportedLanguages.keys.map((lang) {
                        return DropdownMenuItem<String>(
                          value: lang,
                          child: Text(
                            lang,
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _targetLang = val);
                          _ai.setTargetLanguage(val);
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2. Translate Action Button
          GradientButton(
            text: isTranslating ? 'Translating Document...' : 'Translate to $_targetLang',
            icon: Icons.g_translate_rounded,
            gradient: const LinearGradient(colors: [Color(0xFF06B6D4), Color(0xFF0E7490)]),
            isLoading: isTranslating,
            onPressed: isTranslating ? null : _runTranslation,
          ),
          const SizedBox(height: 18),

          // 3. Translated Output Card
          if (isTranslating)
            GlassCard(
              padding: const EdgeInsets.all(32),
              child: const Column(
                children: [
                  CircularProgressIndicator(color: AppColors.secondary),
                  SizedBox(height: 16),
                  Text(
                    'Translating with Neural AI...',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Preserving nuance, terminology & structure',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            )
          else if (translation != null) ...[
            GlassCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.check_circle_rounded, size: 18, color: AppColors.success),
                          const SizedBox(width: 8),
                          Text(
                            '${translation.targetLanguage} Translation',
                            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            tooltip: 'Copy',
                            onPressed: () => _copyTranslation(translation.translatedText),
                          ),
                          IconButton(
                            icon: const Icon(Icons.share_rounded, size: 18),
                            tooltip: 'Share',
                            onPressed: () => _shareTranslation(translation.translatedText),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 16),
                  SelectableText(
                    translation.translatedText,
                    style: const TextStyle(fontSize: 14.5, height: 1.6),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Original Text Accordion Preview
            ExpansionTile(
              title: const Text(
                'Show Original Extracted Text',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    widget.document.ocrFullText ?? 'No original text.',
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
              child: Column(
                children: [
                  const Icon(Icons.translate_rounded, size: 40, color: AppColors.secondary),
                  const SizedBox(height: 14),
                  const Text(
                    'No Translation Yet',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Choose a language above and tap "Translate"',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
