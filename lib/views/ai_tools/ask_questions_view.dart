import 'package:flutter/material.dart';
import '../../models/document_model.dart';
import '../../utils/app_colors.dart';
import 'widgets/ask_ai_chat_tab.dart';

class AskQuestionsView extends StatelessWidget {
  final DocumentModel document;

  const AskQuestionsView({super.key, required this.document});

  @override
  Widget build(BuildContext context) {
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
        title: const Text(
          'Ask Questions',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: AskAIChatTab(document: document),
      ),
    );
  }
}
