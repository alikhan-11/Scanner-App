import 'package:flutter/material.dart';
import '../../../utils/app_colors.dart';
import '../../components/glass_card.dart';

class QuickAIToolsRow extends StatelessWidget {
  final VoidCallback onOcrTap;
  final VoidCallback onSummarizeTap;
  final VoidCallback onTranslateTap;
  final VoidCallback onRewriteTap;
  final VoidCallback onAskAiTap;
  final VoidCallback onPdfTap;

  const QuickAIToolsRow({
    super.key,
    required this.onOcrTap,
    required this.onSummarizeTap,
    required this.onTranslateTap,
    required this.onRewriteTap,
    required this.onAskAiTap,
    required this.onPdfTap,
  });

  @override
  Widget build(BuildContext context) {
    final tools = [
      _ToolItem(
        title: 'OCR Text',
        subtitle: 'Extract text',
        icon: Icons.text_snippet_rounded,
        gradient: const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)]),
        onTap: onOcrTap,
      ),
      _ToolItem(
        title: 'AI Summary',
        subtitle: 'Key insights',
        icon: Icons.auto_awesome_rounded,
        gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)]),
        onTap: onSummarizeTap,
      ),
      _ToolItem(
        title: 'Translate',
        subtitle: '50+ languages',
        icon: Icons.g_translate_rounded,
        gradient: const LinearGradient(colors: [Color(0xFF06B6D4), Color(0xFF0E7490)]),
        onTap: onTranslateTap,
      ),
      _ToolItem(
        title: 'AI Rewrite',
        subtitle: '6 tone styles',
        icon: Icons.draw_rounded,
        gradient: const LinearGradient(colors: [Color(0xFFEC4899), Color(0xFFBE185D)]),
        onTap: onRewriteTap,
      ),
      _ToolItem(
        title: 'Ask AI',
        subtitle: 'Document Q&A',
        icon: Icons.chat_bubble_rounded,
        gradient: const LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFD97706)]),
        onTap: onAskAiTap,
      ),
      _ToolItem(
        title: 'Make PDF',
        subtitle: 'Export & Share',
        icon: Icons.picture_as_pdf_rounded,
        gradient: const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF047857)]),
        onTap: onPdfTap,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'AI Productivity Suite',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
            Text(
              '6 Tools',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryLight,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.05,
          ),
          itemCount: tools.length,
          itemBuilder: (context, index) {
            final tool = tools[index];
            return GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              borderRadius: 16,
              onTap: tool.onTap,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: tool.gradient,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: (tool.gradient.colors.first).withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(tool.icon, color: Colors.white, size: 20),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tool.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tool.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.darkTextMuted
                          : AppColors.lightTextMuted,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ToolItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;
  final VoidCallback onTap;

  _ToolItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });
}
