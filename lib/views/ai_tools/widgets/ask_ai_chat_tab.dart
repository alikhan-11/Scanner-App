import 'package:flutter/material.dart';
import '../../../controllers/ai_controller.dart';
import '../../../models/chat_message_model.dart';
import '../../../models/document_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/helpers.dart';

class AskAIChatTab extends StatefulWidget {
  final DocumentModel document;

  const AskAIChatTab({super.key, required this.document});

  @override
  State<AskAIChatTab> createState() => _AskAIChatTabState();
}

class _AskAIChatTabState extends State<AskAIChatTab> {
  final AIController _ai = AIController();
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final Set<String> _likedMessages = {};
  final Set<String> _dislikedMessages = {};

  @override
  void initState() {
    super.initState();
    _ai.loadDocumentState(widget.document);
    _ai.addListener(_onStateChange);
  }

  @override
  void dispose() {
    _ai.removeListener(_onStateChange);
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) {
      setState(() {});
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendQuestion(String text) {
    if (text.trim().isEmpty) return;
    _inputController.clear();
    _ai.askQuestion(widget.document, text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final messages = _ai.chatMessages;
    final isAsking = _ai.isAskingQuestion;

    return Column(
      children: [
        // Chat Conversation List
        Expanded(
          child: messages.isEmpty && !isAsking
              ? Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.primaryLight, size: 36),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Ask AI Anything',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Ask questions, get explanations, calculate totals, or explore document details with AI.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: AppColors.darkTextMuted),
                        ),
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            _buildSuggestionChip('Summarize this document'),
                            _buildSuggestionChip('What are the key points?'),
                            _buildSuggestionChip('Explain in simple terms'),
                            _buildSuggestionChip('Are there any dates or amounts?'),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  itemCount: messages.length + (isAsking ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == messages.length && isAsking) {
                      return _buildThinkingBubble();
                    }
                    final msg = messages[index];
                    return _buildMessageItem(msg);
                  },
                ),
        ),

        // Bottom Input Bar Matching Screenshot 4
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: AppColors.darkBackground,
            border: Border(top: BorderSide(color: AppColors.darkBorder, width: 1)),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF121629),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: AppColors.darkBorder),
                    ),
                    child: TextField(
                      controller: _inputController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (val) => _sendQuestion(val),
                      style: const TextStyle(color: Colors.white, fontSize: 13.5),
                      decoration: const InputDecoration(
                        hintText: 'Ask anything about your document...',
                        hintStyle: TextStyle(color: AppColors.darkTextMuted, fontSize: 13),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: isAsking ? null : () => _sendQuestion(_inputController.text),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: isAsking
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.arrow_outward_rounded, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMessageItem(ChatMessageModel msg) {
    final isUser = msg.role == MessageRole.user;

    if (isUser) {
      // User Purple Bubble (Right aligned)
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const SizedBox(width: 48),
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  gradient: AppColors.userBubbleGradient,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF5C4CE5).withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  msg.content,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      // Assistant White Bubble (Left aligned) matching Screenshot 4
      final isLiked = _likedMessages.contains(msg.id);
      final isDisliked = _dislikedMessages.contains(msg.id);

      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SelectableText(
                      msg.content,
                      style: const TextStyle(
                        color: Color(0xFF1E293B),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Action footer: Thumbs up, Thumbs down, Copy
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Helpers.copyToClipboard(context, msg.content),
                          child: const Icon(Icons.copy_rounded, size: 16, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(width: 14),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              if (isLiked) {
                                _likedMessages.remove(msg.id);
                              } else {
                                _likedMessages.add(msg.id);
                                _dislikedMessages.remove(msg.id);
                              }
                            });
                          },
                          child: Icon(
                            isLiked ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
                            size: 16,
                            color: isLiked ? AppColors.primary : const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(width: 14),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              if (isDisliked) {
                                _dislikedMessages.remove(msg.id);
                              } else {
                                _dislikedMessages.add(msg.id);
                                _likedMessages.remove(msg.id);
                              }
                            });
                          },
                          child: Icon(
                            isDisliked ? Icons.thumb_down_rounded : Icons.thumb_down_outlined,
                            size: 16,
                            color: isDisliked ? AppColors.error : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 48),
          ],
        ),
      );
    }
  }

  Widget _buildThinkingBubble() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                ),
                SizedBox(width: 10),
                Text(
                  'Analyzing message...',
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF1E293B), fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionChip(String text) {
    return ActionChip(
      backgroundColor: const Color(0xFF161B2E),
      side: const BorderSide(color: Color(0xFF2A3352)),
      label: Text(text, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      onPressed: () => _sendQuestion(text),
    );
  }
}
