import 'package:flutter/material.dart';
import '../../../controllers/ai_controller.dart';
import '../../../models/ai_models.dart';
import '../../../models/document_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/helpers.dart';

class SummarizerTab extends StatefulWidget {
  final DocumentModel document;

  const SummarizerTab({super.key, required this.document});

  @override
  State<SummarizerTab> createState() => _SummarizerTabState();
}

class _SummarizerTabState extends State<SummarizerTab> {
  final AIController _ai = AIController();
  SummaryLength _selectedLength = SummaryLength.short;

  @override
  void initState() {
    super.initState();
    _ai.addListener(_onStateChange);
    _ai.loadDocumentState(widget.document);
    final hasText = (widget.document.ocrFullText != null && widget.document.ocrFullText!.trim().isNotEmpty) ||
        widget.document.pages.any((p) => p.extractedText != null && p.extractedText!.trim().isNotEmpty);
    if (widget.document.summary == null && hasText) {
      _generateSummary();
    }
  }

  @override
  void dispose() {
    _ai.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  void _generateSummary({SummaryLength? length}) {
    final hasText = (widget.document.ocrFullText != null && widget.document.ocrFullText!.trim().isNotEmpty) ||
        widget.document.pages.any((p) => p.extractedText != null && p.extractedText!.trim().isNotEmpty);
    if (!hasText) {
      Helpers.showSnackBar(context, 'No document text found to summarize. Please scan or run OCR first.', isError: true);
      return;
    }
    final target = length ?? _selectedLength;
    setState(() => _selectedLength = target);
    _ai.generateSummary(widget.document, length: target);
  }

  void _copySummary(AISummaryModel summary) {
    final buffer = StringBuffer();
    buffer.writeln(summary.summaryText);
    if (summary.bulletPoints.isNotEmpty) {
      buffer.writeln('\nKey Points:');
      for (final bp in summary.bulletPoints) {
        buffer.writeln('• $bp');
      }
    }
    Helpers.copyToClipboard(context, buffer.toString(), message: 'Summary copied to clipboard!');
  }

  void _shareSummary(AISummaryModel summary) {
    final buffer = StringBuffer();
    buffer.writeln('AI Summary - ${widget.document.title}\n');
    buffer.writeln(summary.summaryText);
    if (summary.bulletPoints.isNotEmpty) {
      buffer.writeln('\nKey Points:');
      for (final bp in summary.bulletPoints) {
        buffer.writeln('• $bp');
      }
    }
    Helpers.shareText(buffer.toString(), subject: 'AI Summary - ${widget.document.title}');
  }

  @override
  Widget build(BuildContext context) {
    final summary = _ai.currentSummary ?? widget.document.summary;
    final isSummarizing = _ai.isSummarizing;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. 3 Length Filter Pills matching Screenshot 3
          Row(
            children: [
              Expanded(
                child: _buildLengthPill(
                  label: 'Short',
                  length: SummaryLength.short,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildLengthPill(
                  label: 'Medium',
                  length: SummaryLength.medium,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildLengthPill(
                  label: 'Detailed',
                  length: SummaryLength.detailed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 2. White Summary Card matching Screenshot 3
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: isSummarizing
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Column(
                        children: [
                          CircularProgressIndicator(color: AppColors.primary),
                          SizedBox(height: 16),
                          Text(
                            'Summarizing with AI...',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                          ),
                        ],
                      ),
                    ),
                  )
                : (summary != null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top Green Summary Badge
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.format_list_bulleted_rounded, color: Color(0xFF10B981), size: 16),
                                    SizedBox(width: 6),
                                    Text(
                                      'Summary',
                                      style: TextStyle(
                                        color: Color(0xFF10B981),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Summary Paragraph Text
                          Text(
                            summary.summaryText,
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.55,
                              color: Color(0xFF1E293B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (summary.bulletPoints.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            // Key Points Section Header
                            const Text(
                              'Key Points',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Bullet Points with Green Checkmarks
                            ...summary.bulletPoints.map((point) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: Color(0xFF10B981),
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        point,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          height: 1.45,
                                          color: Color(0xFF334155),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ],
                      )
                    : Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 30),
                          child: Column(
                            children: [
                              const Icon(Icons.auto_awesome_rounded, size: 36, color: Color(0xFF64748B)),
                              const SizedBox(height: 12),
                              const Text(
                                'Tap a filter above to generate summary',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                              ),
                            ],
                          ),
                        ),
                      )),
          ),
          const SizedBox(height: 20),

          // 3. Bottom Copy and Share Buttons matching Screenshot 3
          if (summary != null)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _copySummary(summary),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: AppColors.darkBorder, width: 1.2),
                      backgroundColor: const Color(0xFF121629),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 18, color: Colors.white),
                    label: const Text('Copy', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _shareSummary(summary),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: AppColors.darkBorder, width: 1.2),
                      backgroundColor: const Color(0xFF121629),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.share_outlined, size: 18, color: Colors.white),
                    label: const Text('Share', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildLengthPill({required String label, required SummaryLength length}) {
    final isSelected = _selectedLength == length;

    return GestureDetector(
      onTap: () => _generateSummary(length: length),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.primaryGradient : null,
          color: isSelected ? null : const Color(0xFF121629),
          borderRadius: BorderRadius.circular(20),
          border: isSelected
              ? null
              : Border.all(color: AppColors.darkBorder, width: 1),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? Colors.white : AppColors.darkTextMuted,
            ),
          ),
        ),
      ),
    );
  }
}
