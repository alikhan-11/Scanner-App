import 'package:flutter/material.dart';
import '../../controllers/document_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';
import '../components/empty_state_view.dart';
import '../components/glass_card.dart';
import '../document/document_detail_view.dart';

class HistorySearchView extends StatefulWidget {
  const HistorySearchView({super.key});

  @override
  State<HistorySearchView> createState() => _HistorySearchViewState();
}

class _HistorySearchViewState extends State<HistorySearchView> {
  final DocumentController _docController = DocumentController();
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedIds = {};
  bool _isSelectionMode = false;
  bool _showFavoritesOnly = false;

  @override
  void initState() {
    super.initState();
    _docController.addListener(_onStateChange);
  }

  @override
  void dispose() {
    _docController.removeListener(_onStateChange);
    _searchController.dispose();
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) _isSelectionMode = false;
      } else {
        _selectedIds.add(id);
        _isSelectionMode = true;
      }
    });
  }

  void _deleteSelected() {
    if (_selectedIds.isEmpty) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${_selectedIds.length} Documents?'),
        content: const Text('Are you sure you want to delete the selected documents? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(context);
              final idsToDelete = List<String>.from(_selectedIds);
              setState(() {
                _selectedIds.clear();
                _isSelectionMode = false;
              });
              await _docController.deleteMultipleDocuments(idsToDelete);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _clearCompleteHistory() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Complete History?'),
        content: const Text('This will permanently delete all scanned documents, extracted text, and AI histories from this device.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(context);
              await _docController.clearAllHistory();
            },
            child: const Text('Clear All', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    var docs = _docController.filteredDocuments;
    if (_showFavoritesOnly) {
      docs = docs.where((d) => d.isFavorite).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: _isSelectionMode
            ? Text('${_selectedIds.length} Selected', style: const TextStyle(fontWeight: FontWeight.w700))
            : const Text('Document History & Search', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          if (_isSelectionMode) ...[
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
              tooltip: 'Delete Selected',
              onPressed: _deleteSelected,
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded),
              tooltip: 'Cancel Selection',
              onPressed: () => setState(() {
                _selectedIds.clear();
                _isSelectionMode = false;
              }),
            ),
          ] else ...[
            IconButton(
              icon: Icon(
                _showFavoritesOnly ? Icons.star_rounded : Icons.star_outline_rounded,
                color: _showFavoritesOnly ? Colors.amber : null,
              ),
              tooltip: 'Favorites Only',
              onPressed: () => setState(() => _showFavoritesOnly = !_showFavoritesOnly),
            ),
            PopupMenuButton<String>(
              onSelected: (val) {
                if (val == 'clear_all') _clearCompleteHistory();
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'clear_all',
                  child: Row(
                    children: [
                      Icon(Icons.delete_forever_rounded, color: AppColors.error, size: 18),
                      SizedBox(width: 8),
                      Text('Clear Complete History', style: TextStyle(color: AppColors.error, fontSize: 13.5)),
                    ],
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          // 1. Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => _docController.setSearchQuery(val),
              decoration: InputDecoration(
                hintText: 'Search title, OCR text, or summary...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          _docController.setSearchQuery('');
                        },
                      )
                    : null,
              ),
            ),
          ),

          // 2. Results Counter / Filter Strip
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${docs.length} ${docs.length == 1 ? "document" : "documents"} found',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (_showFavoritesOnly)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      '⭐ Favorites Filter Active',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amber),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // 3. Document List
          Expanded(
            child: docs.isEmpty
                ? EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: _searchController.text.isNotEmpty ? 'No Matching Documents' : 'No History Available',
                    description: _searchController.text.isNotEmpty
                        ? 'Try searching with another keyword or document title.'
                        : 'Your scanned and imported documents will appear here.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: docs.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final isSelected = _selectedIds.contains(doc.id);

                      return GestureDetector(
                        onLongPress: () => _toggleSelection(doc.id),
                        child: GlassCard(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          borderRadius: 14,
                          customBorder: isSelected
                              ? Border.all(color: AppColors.primary, width: 2)
                              : null,
                          onTap: () {
                            if (_isSelectionMode) {
                              _toggleSelection(doc.id);
                            } else {
                              _docController.selectDocument(doc);
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => DocumentDetailView(document: doc),
                                ),
                              );
                            }
                          },
                          child: Row(
                            children: [
                              if (_isSelectionMode) ...[
                                Icon(
                                  isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                  color: isSelected ? AppColors.primary : Colors.grey,
                                  size: 22,
                                ),
                                const SizedBox(width: 12),
                              ],
                              // Document Icon / Thumbnail
                              Container(
                                width: 44,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.description_rounded, color: AppColors.primaryLight, size: 24),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            doc.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                                          ),
                                        ),
                                        if (doc.isFavorite)
                                          const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${Helpers.formatDate(doc.createdAt)} • ${doc.pageCount} ${doc.pageCount == 1 ? "page" : "pages"}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                      ),
                                    ),
                                    if (doc.ocrFullText != null && doc.ocrFullText!.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        doc.ocrFullText!.replaceAll('\n', ' ').trim(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontStyle: FontStyle.italic,
                                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded, size: 20, color: Colors.grey),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
