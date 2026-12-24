import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ged/core/database/app_database.dart';
import 'package:ged/core/errors/app_exception.dart';
import 'package:ged/core/storage/local_storage_service.dart';
import 'package:ged/core/theme/app_theme.dart';
import 'package:ged/features/documents/data/repositories/drift_document_repository.dart';
import 'package:ged/features/documents/domain/models/document_item.dart';
import 'package:ged/features/pdf_editor/data/services/pdf_export_service.dart';
import 'package:ged/features/pdf_editor/domain/models/editor_element.dart';
import 'package:ged/features/pdf_editor/domain/utils/pdf_coordinate_converter.dart';
import 'package:ged/features/pdf_editor/presentation/widgets/editor_selection_bar.dart';
import 'package:path/path.dart' as p;
import 'package:pdfium_dart/pdfium_dart.dart' as pdfium_lib;

void main() {
  group('Rotated PDF coordinate conversion', () {
    test('maps display rects accurately for 90, 180, and 270 degree rotations',
        () {
      const displayRect = Rect.fromLTWH(50, 100, 120, 40);

      final rot90 = PdfCoordinateConverter.displayRectToPdfRect(
        displayRect: displayRect,
        unrotatedPageWidth: 600,
        unrotatedPageHeight: 800,
        rotationQuarterTurns: 1,
      );
      expect(rot90.width, 40);
      expect(rot90.height, 120);

      final rot180 = PdfCoordinateConverter.displayRectToPdfRect(
        displayRect: displayRect,
        unrotatedPageWidth: 600,
        unrotatedPageHeight: 800,
        rotationQuarterTurns: 2,
      );
      expect(rot180.width, 120);
      expect(rot180.height, 40);

      final rot270 = PdfCoordinateConverter.displayRectToPdfRect(
        displayRect: displayRect,
        unrotatedPageWidth: 600,
        unrotatedPageHeight: 800,
        rotationQuarterTurns: 3,
      );
      expect(rot270.width, 40);
      expect(rot270.height, 120);
    });
  });

  group('Export failure safety & stale temp cleanup', () {
    late Directory testRoot;
    late AppDatabase db;
    late LocalStorageService storageService;
    late DriftDocumentRepository repository;
    late PdfExportService exportService;

    setUp(() async {
      testRoot = await Directory.systemTemp.createTemp('ged_m5_test_');
      final docsDir = Directory(p.join(testRoot.path, 'docs'));
      final tempDir = Directory(p.join(testRoot.path, 'temp'));
      await docsDir.create(recursive: true);
      await tempDir.create(recursive: true);

      db = AppDatabase(NativeDatabase.memory());
      storageService = LocalStorageService(
        documentsDirProvider: () async => docsDir,
        tempDirProvider: () async => tempDir,
      );
      repository = DriftDocumentRepository(db);
      final pdfium = pdfium_lib.getPdfium()..FPDF_InitLibrary();

      exportService = PdfExportService(
        storageService: storageService,
        documentRepository: repository,
        pdfium: pdfium,
      );
    });

    tearDown(() async {
      await db.close();
      if (await testRoot.exists()) {
        await testRoot.delete(recursive: true);
      }
    });

    test('failed export on corrupted PDF preserves existing edited file and leaves no temp files',
        () async {
      final dirs = await storageService.initialize();
      final badOriginal = File(p.join(dirs.originalPdfs.path, 'corrupt.pdf'));
      await badOriginal.writeAsString('NOT A VALID PDF');

      final existingEdited = File(p.join(dirs.editedPdfs.path, 'good_edited.pdf'));
      await existingEdited.writeAsString('%PDF-1.7 valid previous export');

      final now = DateTime.now();
      final doc = DocumentItem(
        id: 'doc-corrupt',
        title: 'Corrupt Doc',
        originalFilePath: badOriginal.path,
        editedFilePath: existingEdited.path,
        status: DocumentStatus.edited,
        createdAt: now,
        updatedAt: now,
      );
      await repository.save(doc);

      await expectLater(
        exportService.exportEditedPdf(
          document: doc,
          elements: const [
            EditorElement(
              id: 'e1',
              pageIndex: 0,
              x: 40,
              y: 40,
              width: 100,
              height: 30,
              type: EditorElementType.text,
              text: 'Test',
            ),
          ],
        ),
        throwsA(isA<StorageException>()),
      );

      // Existing edited file and DB record remain untouched.
      expect(await existingEdited.exists(), isTrue);
      expect(
        await existingEdited.readAsString(),
        '%PDF-1.7 valid previous export',
      );
      expect(
        (await repository.getById('doc-corrupt'))?.editedFilePath,
        existingEdited.path,
      );
      expect(await dirs.temp.list().toList(), isEmpty);
    });

    test('cleanupStaleTempFiles deletes old files while keeping recent files',
        () async {
      final dirs = await storageService.initialize();
      final recentFile = File(p.join(dirs.temp.path, 'recent.pdf'));
      await recentFile.writeAsString('recent');

      // With maxAge = 24 hours, recent file is preserved.
      final deletedRecent = await storageService.cleanupStaleTempFiles(
        maxAge: const Duration(hours: 24),
      );
      expect(deletedRecent, 0);
      expect(await recentFile.exists(), isTrue);

      // With negative maxAge (cutoff in future), file is treated as stale and cleaned.
      final deletedStale = await storageService.cleanupStaleTempFiles(
        maxAge: const Duration(seconds: -1),
      );
      expect(deletedStale, 1);
      expect(await recentFile.exists(), isFalse);
    });
  });

  testWidgets('EditorSelectionBar exposes accessible color semantics and 48dp touch targets',
      (tester) async {
    const element = EditorElement(
      id: 't1',
      pageIndex: 0,
      x: 20,
      y: 20,
      width: 120,
      height: 32,
      type: EditorElementType.text,
      text: 'Sample',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: EditorSelectionBar(
            element: element,
            onEdit: () {},
            onDuplicate: () {},
            onNudge: (_, _) {},
            onDelete: () {},
            onFontSizeChanged: (_) {},
            onColorChanged: (_) {},
          ),
        ),
      ),
    );

    expect(find.bySemanticsLabel('Charcoal text color'), findsOneWidget);
    expect(find.bySemanticsLabel('Forest green text color'), findsOneWidget);
    expect(find.bySemanticsLabel('Navy blue text color'), findsOneWidget);
    expect(find.bySemanticsLabel('Deep red text color'), findsOneWidget);

    final deleteSize = tester.getSize(find.byTooltip('Delete'));
    expect(deleteSize.width, greaterThanOrEqualTo(48));
    expect(deleteSize.height, greaterThanOrEqualTo(48));
  });
}

