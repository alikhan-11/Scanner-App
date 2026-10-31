import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../../controllers/pdf_controller.dart';
import '../../models/document_model.dart';
import '../../services/pdf_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';
import '../components/gradient_button.dart';

class PDFPreviewView extends StatefulWidget {
  final DocumentModel document;

  const PDFPreviewView({super.key, required this.document});

  @override
  State<PDFPreviewView> createState() => _PDFPreviewViewState();
}

class _PDFPreviewViewState extends State<PDFPreviewView> {
  final PDFController _pdfController = PDFController();
  final TextEditingController _titleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.document.title;
    _pdfController.setPdfTitle(widget.document.title);
    _pdfController.addListener(_onStateChange);
  }

  @override
  void dispose() {
    _pdfController.removeListener(_onStateChange);
    _titleController.dispose();
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  Future<void> _exportAndSave() async {
    final path = await _pdfController.exportAndSavePdf(widget.document);
    if (path != null && mounted) {
      Helpers.showSnackBar(context, 'PDF saved to device storage!', isSuccess: true);
    }
  }

  Future<void> _sharePdf() async {
    await _pdfController.sharePdf(widget.document);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Creator & Preview', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            tooltip: 'Share PDF',
            onPressed: _sharePdf,
          ),
          IconButton(
            icon: const Icon(Icons.print_rounded),
            tooltip: 'Print PDF',
            onPressed: () => _pdfController.printPdf(widget.document),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          // 1. Real-time PDF Interactive Preview
          Expanded(
            child: PdfPreview(
              build: (format) => PDFService().generatePdfBytes(
                document: widget.document,
                quality: _pdfController.selectedQuality,
                includeOcrTextPage: _pdfController.includeOcrText,
                addWatermark: _pdfController.addWatermark,
                customTitle: _titleController.text.trim().isNotEmpty ? _titleController.text.trim() : widget.document.title,
              ),
              canChangePageFormat: false,
              canChangeOrientation: false,
              canDebug: false,
              useActions: false, // We use custom styled actions below
              scrollViewDecoration: BoxDecoration(
                color: isDark ? AppColors.darkBackground : const Color(0xFFE2E8F0),
              ),
              previewPageMargin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              loadingWidget: const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
          ),

          // 3. Export & Share Action Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : Colors.white,
              border: Border(top: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: OutlinedButton.icon(
                      onPressed: _pdfController.isGenerating ? null : _exportAndSave,
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: const Text('Save PDF', style: TextStyle(fontSize: 13.5)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 6,
                    child: GradientButton(
                      text: 'Share PDF',
                      icon: Icons.share_rounded,
                      height: 48,
                      gradient: const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF047857)]),
                      isLoading: _pdfController.isGenerating,
                      onPressed: _sharePdf,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
