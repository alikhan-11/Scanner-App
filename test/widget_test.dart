import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:scanner/models/ai_models.dart';
import 'package:scanner/models/app_settings_model.dart';
import 'package:scanner/models/document_model.dart';
import 'package:scanner/models/ocr_result_model.dart';
import 'package:scanner/models/scan_page_model.dart';
import 'package:scanner/views/ai_tools/all_tools_view.dart';
import 'package:scanner/views/main_navigation_shell.dart';
import 'package:scanner/views/ocr/ocr_editor_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Model & Logic Tests', () {
    test('OCRResultModel metrics calculation test', () {
      final ocr = OCRResultModel(
        fullText: 'Hello world this is a test document with OCR',
        blocks: [
          OCRBlock(text: 'Hello world', lines: ['Hello world']),
        ],
      );

      expect(ocr.wordCount, equals(9));
      expect(ocr.charCount, equals(44));
      expect(ocr.lineCount, equals(1));
    });

    test('AISummaryModel serialization test', () {
      final summary = AISummaryModel(
        length: SummaryLength.detailed,
        summaryText: 'Comprehensive analytical summary text.',
        bulletPoints: ['Point 1', 'Point 2'],
        highlights: ['Highlight 1'],
      );

      final json = summary.toJson();
      final decoded = AISummaryModel.fromJson(json);

      expect(decoded.length, equals(SummaryLength.detailed));
      expect(decoded.summaryText, equals(summary.summaryText));
      expect(decoded.bulletPoints.length, equals(2));
      expect(decoded.highlights.length, equals(1));
    });

    test('AppSettingsModel default configurations test', () {
      final settings = AppSettingsModel();

      expect(settings.isDarkMode, isTrue);
      expect(settings.isPremium, isFalse);
      expect(settings.selectedAiModel, equals('gemini-2.0-flash'));
      expect(settings.ocrEngine, equals(OCREnginePreference.auto));
    });

    test('DocumentModel creation and page tracking test', () {
      final page = ScanPageModel(
        id: 'p1',
        originalImagePath: '/path/to/img.jpg',
        filterMode: PageFilterMode.magicColor,
      );

      final doc = DocumentModel(
        id: 'doc1',
        title: 'Invoice 2026',
        pages: [page],
        ocrFullText: 'Invoice #1002',
      );

      expect(doc.pageCount, equals(1));
      expect(doc.hasOcr, isTrue);
      expect(doc.hasPdf, isFalse);
      expect(doc.title, equals('Invoice 2026'));
    });
  });

  group('Widget Tests', () {
    testWidgets('OCREditorView renders Extracted Text and all AI Tools properly', (WidgetTester tester) async {
      final doc = DocumentModel(
        id: 'doc_test',
        title: 'AGREEMENT',
        pages: [],
        ocrFullText: 'Sample extracted text content for contract agreement.',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: OCREditorView(document: doc),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Create PDF'), findsWidgets);
      expect(find.text('AI Tools'), findsOneWidget);
      expect(find.text('Sample extracted text content for contract agreement.'), findsOneWidget);
    });

    testWidgets('AllToolsView renders all AI and Scanner utilities properly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AllToolsView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('All Tools'), findsOneWidget);
      expect(find.text('AI PRODUCTIVITY STUDIO'), findsOneWidget);
      expect(find.text('AI TOOLS'), findsOneWidget);
      expect(find.text('Summarize'), findsOneWidget);
      expect(find.text('Translate'), findsOneWidget);
      expect(find.text('Rewrite'), findsOneWidget);
      expect(find.text('Ask Question'), findsOneWidget);
      expect(find.text('AI Workbench'), findsOneWidget);
      expect(find.text('SCANNER & PDF UTILITIES'), findsOneWidget);
      expect(find.text('Scan Document'), findsOneWidget);
      expect(find.text('Create PDF'), findsOneWidget);
    });

    testWidgets('MainNavigationShell switches to Tools tab properly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MainNavigationShell(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tools'), findsOneWidget);
      await tester.tap(find.text('Tools'));
      await tester.pumpAndSettle();

      expect(find.text('All Tools'), findsOneWidget);
    });
  });
}
