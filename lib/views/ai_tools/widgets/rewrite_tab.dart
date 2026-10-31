import 'package:flutter/material.dart';
import '../../../controllers/ai_controller.dart';
import '../../../models/document_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/helpers.dart';
import '../../components/glass_card.dart';
import '../../components/gradient_button.dart';

class RewriteTab extends StatefulWidget {
  final DocumentModel document;

  const RewriteTab({super.key, required this.document});

  @override
  State<RewriteTab> createState() => _RewriteTabState();
}

class _RewriteTabState extends State<RewriteTab> {
  final AIController _ai = AIController();
  String _selectedTone = 'professional';

  @override
  void initState() {
    super.initState();
    _ai.addListener(_onStateChange);
    _ai.loadDocumentState(widget.document);
    _selectedTone = _ai.selectedToneId;
  }

  @override
  void dispose() {
    _ai.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  void _runRewrite() {
    final hasText = (widget.document.ocrFullText != null && widget.document.ocrFullText!.trim().isNotEmpty) ||
        widget.document.pages.any((p) => p.extractedText != null && p.extractedText!.trim().isNotEmpty);
    if (!hasText) {
      Helpers.showSnackBar(context, 'No document text found to rewrite. Please scan or run OCR first.', isError: true);
      return;
    }
    _ai.rewriteText(widget.document, toneId: _selectedTone);
  }

  void _copyRewrite(String text) {
    Helpers.copyToClipboard(context, text, message: 'Rewritten text copied!');
  }

  void _shareRewrite(String text) {
    Helpers.shareText(text, subject: 'AI Rewritten - ${widget.document.title}');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rewrite = _ai.currentRewrite;
    final isRewriting = _ai.isRewriting;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Tone Selector Header
          const Text(
            'Select Rewrite Tone & Style',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),

          // Tone Cards Grid (Zero-Overflow Guaranteed)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.15,
            ),
            itemCount: AppConstants.rewriteTones.length,
            itemBuilder: (context, index) {
              final tone = AppConstants.rewriteTones[index];
              final isSelected = _selectedTone == tone['id'];

              return GestureDetector(
                onTap: () {
                  setState(() => _selectedTone = tone['id'] as String);
                  _ai.setRewriteTone(tone['id'] as String);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFEC4899).withValues(alpha: 0.15)
                        : (isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? const Color(0xFFEC4899) : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(tone['icon'] as String, style: const TextStyle(fontSize: 18)),
                      const SizedBox(height: 4),
                      Flexible(
                        child: Text(
                          tone['label'] as String,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? const Color(0xFFEC4899)
                                : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // 2. Action Button
          GradientButton(
            text: isRewriting ? 'Rewriting with AI...' : 'Rewrite in ${_selectedTone.toUpperCase()} Style',
            icon: Icons.draw_rounded,
            gradient: const LinearGradient(colors: [Color(0xFFEC4899), Color(0xFFBE185D)]),
            isLoading: isRewriting,
            onPressed: isRewriting ? null : _runRewrite,
          ),
          const SizedBox(height: 18),

          // 3. Rewritten Result Card (Zero-Overflow Guaranteed)
          if (isRewriting)
            GlassCard(
              padding: const EdgeInsets.all(32),
              child: const Column(
                children: [
                  CircularProgressIndicator(color: Color(0xFFEC4899)),
                  SizedBox(height: 16),
                  Text(
                    'Styling & Polishing Text...',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Re-crafting grammar, flow, vocabulary and tone',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            )
          else if (rewrite != null) ...[
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_rounded, size: 18, color: AppColors.success),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${rewrite.toneId.toUpperCase()} Version',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            tooltip: 'Copy',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _copyRewrite(rewrite.rewrittenText),
                          ),
                          IconButton(
                            icon: const Icon(Icons.share_rounded, size: 18),
                            tooltip: 'Share',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _shareRewrite(rewrite.rewrittenText),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 16),
                  SelectableText(
                    rewrite.rewrittenText,
                    style: const TextStyle(fontSize: 14.5, height: 1.6),
                  ),
                  if (rewrite.improvementsMade.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const Divider(height: 16),
                    const Text(
                      'Improvements Applied:',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFEC4899)),
                    ),
                    const SizedBox(height: 8),
                    ...rewrite.improvementsMade.map((imp) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Icon(Icons.done_all_rounded, size: 15, color: AppColors.success),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  imp,
                                  style: const TextStyle(fontSize: 12.5, height: 1.35),
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                ],
              ),
            ),
          ] else ...[
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
              child: Column(
                children: [
                  const Icon(Icons.draw_rounded, size: 40, color: Color(0xFFEC4899)),
                  const SizedBox(height: 14),
                  const Text(
                    'No Rewrite Generated Yet',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Select a tone preset above and tap "Rewrite"',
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
