import 'package:flutter/material.dart';
import '../../controllers/ai_controller.dart';
import '../../models/document_model.dart';
import '../../utils/app_colors.dart';
import 'widgets/summarizer_tab.dart';
import 'widgets/translator_tab.dart';
import 'widgets/rewrite_tab.dart';
import 'widgets/ask_ai_chat_tab.dart';

class AIWorkbenchView extends StatefulWidget {
  final DocumentModel document;
  final int initialTabIndex;

  const AIWorkbenchView({
    super.key,
    required this.document,
    this.initialTabIndex = 0,
  });

  @override
  State<AIWorkbenchView> createState() => _AIWorkbenchViewState();
}

class _AIWorkbenchViewState extends State<AIWorkbenchView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AIController _ai = AIController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 3),
    );
    _ai.loadDocumentState(widget.document);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AI Productivity Studio',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              widget.document.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          dividerColor: Colors.transparent,
          indicatorColor: AppColors.primaryLight,
          labelColor: AppColors.primaryLight,
          unselectedLabelColor: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
          tabs: const [
            Tab(icon: Icon(Icons.auto_awesome_rounded, size: 18), text: 'Summarize'),
            Tab(icon: Icon(Icons.g_translate_rounded, size: 18), text: 'Translate'),
            Tab(icon: Icon(Icons.draw_rounded, size: 18), text: 'Rewrite'),
            Tab(icon: Icon(Icons.chat_bubble_rounded, size: 18), text: 'Ask AI'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 1. Summarizer Tab
          SummarizerTab(document: widget.document),

          // 2. Translator Tab
          TranslatorTab(document: widget.document),

          // 3. Rewrite Tab
          RewriteTab(document: widget.document),

          // 4. Ask AI Tab
          AskAIChatTab(document: widget.document),
        ],
      ),
    );
  }
}
