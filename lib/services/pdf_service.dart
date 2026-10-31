import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/document_model.dart';
import 'storage_service.dart';

class PDFService {
  static final PDFService _instance = PDFService._internal();
  factory PDFService() => _instance;
  PDFService._internal();

  /// Generates a PDF document from a DocumentModel
  Future<Uint8List> generatePdfBytes({
    required DocumentModel document,
    String quality = 'Balanced (150 DPI)',
    bool includeOcrTextPage = false,
    bool addWatermark = false,
    String? customTitle,
  }) async {
    final pdf = pw.Document(
      title: customTitle ?? document.title,
      author: 'AI Scanner & Document Assistant',
      creator: 'AI Scanner',
    );

    final title = customTitle ?? document.title;
    final font = await PdfGoogleFonts.plusJakartaSansRegular();
    final fontBold = await PdfGoogleFonts.plusJakartaSansBold();

    int addedPagesCount = 0;

    // 1. Add Image Pages
    for (int i = 0; i < document.pages.length; i++) {
      final page = document.pages[i];
      Uint8List? imageBytes;

      if (page.memoryBytes != null) {
        imageBytes = page.memoryBytes;
      } else if (!kIsWeb && page.effectiveImagePath.isNotEmpty) {
        final file = File(page.effectiveImagePath);
        if (await file.exists()) {
          imageBytes = await file.readAsBytes();
        }
      }

      if (imageBytes != null) {
        final pdfImage = pw.MemoryImage(imageBytes);

        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(20),
            build: (pw.Context context) {
              return pw.Stack(
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                    children: [
                      // Header
                      pw.Container(
                        padding: const pw.EdgeInsets.only(bottom: 8),
                        decoration: const pw.BoxDecoration(
                          border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5)),
                        ),
                        child: pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              title,
                              style: pw.TextStyle(font: fontBold, fontSize: 10, color: PdfColors.grey700),
                            ),
                            pw.Text(
                              'Page ${i + 1} of ${document.pages.length}',
                              style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey500),
                            ),
                          ],
                        ),
                      ),
                      pw.SizedBox(height: 12),
                      // Scanned Image
                      pw.Expanded(
                        child: pw.Center(
                          child: pw.Image(
                            pdfImage,
                            fit: pw.BoxFit.contain,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (addWatermark)
                    pw.Positioned.fill(
                      child: pw.Center(
                        child: pw.Transform.rotate(
                          angle: -0.5,
                          child: pw.Text(
                            'SCANNED WITH AI SCANNER',
                            style: pw.TextStyle(
                              font: fontBold,
                              fontSize: 28,
                              color: const PdfColor(0.88, 0.90, 1.0, 0.25),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        );
        addedPagesCount++;
      }
    }

    // 2. Add OCR Extracted Text Appendix Page or Main Text Page if no images exist
    final hasText = document.ocrFullText != null && document.ocrFullText!.trim().isNotEmpty;
    if ((includeOcrTextPage && hasText) || (addedPagesCount == 0)) {
      final contentText = hasText ? document.ocrFullText! : 'Scanned Document: $title\n\nNo image data or text content available.';
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (pw.Context context) {
            return pw.Stack(
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      title.toUpperCase(),
                      style: pw.TextStyle(font: fontBold, fontSize: 16, color: PdfColors.indigo900),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Document Record • Created: ${document.createdAt.toString().substring(0, 16)}',
                      style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey600),
                    ),
                    pw.Divider(color: PdfColors.grey300, thickness: 0.5),
                    pw.SizedBox(height: 12),
                    pw.Expanded(
                      child: pw.Text(
                        contentText,
                        style: pw.TextStyle(font: font, fontSize: 10, lineSpacing: 2, color: PdfColors.black),
                      ),
                    ),
                  ],
                ),
                if (addWatermark)
                  pw.Positioned.fill(
                    child: pw.Center(
                      child: pw.Transform.rotate(
                        angle: -0.5,
                        child: pw.Text(
                          'SCANNED WITH AI SCANNER',
                          style: pw.TextStyle(
                            font: fontBold,
                            fontSize: 28,
                            color: const PdfColor(0.88, 0.90, 1.0, 0.25),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      );
    }

    return await pdf.save();
  }

  /// Generates and saves PDF to device storage
  Future<String> createAndSavePdf({
    required DocumentModel document,
    String quality = 'Balanced (150 DPI)',
    bool includeOcrTextPage = false,
    bool addWatermark = false,
    String? customTitle,
  }) async {
    final pdfBytes = await generatePdfBytes(
      document: document,
      quality: quality,
      includeOcrTextPage: includeOcrTextPage,
      addWatermark: addWatermark,
      customTitle: customTitle,
    );

    final cleanName = (customTitle ?? document.title)
        .replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_')
        .toLowerCase();
    final fileName = '${cleanName}_${DateTime.now().millisecondsSinceEpoch}.pdf';

    return await StorageService().savePdfFile(pdfBytes, fileName);
  }

  /// Direct Print via native printing dialog
  Future<void> printDocument(DocumentModel document) async {
    final pdfBytes = await generatePdfBytes(document: document);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
      name: document.title,
    );
  }
}
