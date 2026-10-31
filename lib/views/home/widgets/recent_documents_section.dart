import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../models/document_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/helpers.dart';
import '../../components/glass_card.dart';

class RecentDocumentsSection extends StatelessWidget {
  final List<DocumentModel> documents;
  final ValueChanged<DocumentModel> onDocumentTap;
  final VoidCallback onViewAllTap;
  final ValueChanged<DocumentModel> onDeleteTap;

  const RecentDocumentsSection({
    super.key,
    required this.documents,
    required this.onDocumentTap,
    required this.onViewAllTap,
    required this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Documents',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
            if (documents.isNotEmpty)
              TextButton(
                onPressed: onViewAllTap,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(50, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'View All (${documents.length})',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryLight,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (documents.isEmpty)
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.document_scanner_outlined, color: AppColors.primaryLight),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'No Scanned Documents Yet',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap "Scan Document" above to capture your first document.',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: documents.length > 5 ? 5 : documents.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final doc = documents[index];
              return _RecentDocTile(
                document: doc,
                onTap: () => onDocumentTap(doc),
                onDelete: () => onDeleteTap(doc),
              );
            },
          ),
      ],
    );
  }
}

class _RecentDocTile extends StatelessWidget {
  final DocumentModel document;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _RecentDocTile({
    required this.document,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget thumbnailWidget;
    if (document.pages.isNotEmpty && document.pages.first.memoryBytes != null) {
      thumbnailWidget = Image.memory(
        document.pages.first.memoryBytes!,
        fit: BoxFit.cover,
        width: 48,
        height: 56,
      );
    } else if (!kIsWeb &&
        document.pages.isNotEmpty &&
        document.pages.first.effectiveImagePath.isNotEmpty &&
        File(document.pages.first.effectiveImagePath).existsSync()) {
      thumbnailWidget = Image.file(
        File(document.pages.first.effectiveImagePath),
        fit: BoxFit.cover,
        width: 48,
        height: 56,
      );
    } else {
      thumbnailWidget = Container(
        width: 48,
        height: 56,
        color: AppColors.primary.withValues(alpha: 0.15),
        child: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.primaryLight, size: 24),
      );
    }

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      borderRadius: 14,
      onTap: onTap,
      child: Row(
        children: [
          // Thumbnail Preview
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: thumbnailWidget,
          ),
          const SizedBox(width: 14),

          // Document Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      Helpers.formatDateShort(document.createdAt),
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 3,
                      height: 3,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${document.pageCount} ${document.pageCount == 1 ? "page" : "pages"}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Feature badges
                Row(
                  children: [
                    if (document.hasOcr)
                      _Badge(label: 'OCR', color: Colors.blue),
                    if (document.hasSummary) ...[
                      const SizedBox(width: 4),
                      _Badge(label: 'AI Summary', color: Colors.purple),
                    ],
                    if (document.hasPdf) ...[
                      const SizedBox(width: 4),
                      _Badge(label: 'PDF', color: Colors.green),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Delete Menu
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert_rounded,
              size: 20,
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            ),
            color: isDark ? AppColors.darkSurface : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            onSelected: (value) {
              if (value == 'delete') {
                onDelete();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 18),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: AppColors.error, fontSize: 13.5)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final MaterialColor color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 0.5),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: color.shade400),
      ),
    );
  }
}
