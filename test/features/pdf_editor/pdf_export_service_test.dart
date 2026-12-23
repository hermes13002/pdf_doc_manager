import 'dart:ffi';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:ffi/ffi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ged/core/database/app_database.dart';
import 'package:ged/core/storage/local_storage_service.dart';
import 'package:ged/features/documents/data/repositories/drift_document_repository.dart';
import 'package:ged/features/documents/domain/models/document_item.dart';
import 'package:ged/features/pdf_editor/data/services/pdf_export_service.dart';
import 'package:ged/features/pdf_editor/domain/models/editor_element.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdfium_dart/pdfium_dart.dart' as pdfium_lib;

typedef _NativeWriteBlock = Int Function(
  Pointer<pdfium_lib.FPDF_FILEWRITE_> self,
  Pointer<Void> data,
  UnsignedLong size,
);

/// Creates a real 2-page PDF on disk using PDFium.
Future<File> _createTwoPagePdf(pdfium_lib.PDFium pdfium, String path) async {
  final doc = pdfium.FPDF_CreateNewDocument();
  final p1 = pdfium.FPDFPage_New(doc, 0, 595, 842);
  pdfium.FPDFPage_GenerateContent(p1);
  pdfium.FPDF_ClosePage(p1);

  final p2 = pdfium.FPDFPage_New(doc, 1, 595, 842);
  pdfium.FPDFPage_GenerateContent(p2);
  pdfium.FPDF_ClosePage(p2);

  final file = File(path);
  final raf = await file.open(mode: FileMode.write);
  int onWriteBlock(
    Pointer<pdfium_lib.FPDF_FILEWRITE_> self,
    Pointer<Void> data,
    int size,
  ) {
    raf.writeFromSync(data.cast<Uint8>().asTypedList(size));
    return 1;
  }

  final callable = NativeCallable<_NativeWriteBlock>.isolateLocal(
    onWriteBlock,
    exceptionalReturn: 0,
  );
  final writer = calloc<pdfium_lib.FPDF_FILEWRITE_>();
  writer.ref.version = 1;
  writer.ref.WriteBlock = callable.nativeFunction;

  try {
    pdfium.FPDF_SaveAsCopy(doc, writer, 0);
  } finally {
    await raf.flush();
    await raf.close();
    callable.close();
    calloc.free(writer);
    pdfium.FPDF_CloseDocument(doc);
  }
  return file;
}

String _extractTextFromPage(
  pdfium_lib.PDFium pdfium,
  String pdfPath,
  int pageIndex,
) {
  final pathPtr = pdfPath.toNativeUtf8();
  final doc = pdfium.FPDF_LoadDocument(pathPtr.cast<Char>(), nullptr);
  calloc.free(pathPtr);
  if (doc == nullptr) {
    return '';
  }

  try {
    final page = pdfium.FPDF_LoadPage(doc, pageIndex);
    if (page == nullptr) {
      return '';
    }
    try {
      final textPage = pdfium.FPDFText_LoadPage(page);
      if (textPage == nullptr) {
        return '';
      }
      try {
        final count = pdfium.FPDFText_CountChars(textPage);
        if (count <= 0) {
          return '';
        }
        final buffer = calloc<UnsignedShort>(count + 1);
        try {
          pdfium.FPDFText_GetText(textPage, 0, count, buffer);
          final units = buffer.cast<Uint16>().asTypedList(count);
          return String.fromCharCodes(units);
        } finally {
          calloc.free(buffer);
        }
      } finally {
        pdfium.FPDFText_ClosePage(textPage);
      }
    } finally {
      pdfium.FPDF_ClosePage(page);
    }
  } finally {
    pdfium.FPDF_CloseDocument(doc);
  }
}

void main() {
  late Directory testRoot;
  late AppDatabase db;
  late LocalStorageService storageService;
  late DriftDocumentRepository repository;
  late pdfium_lib.PDFium pdfium;
  late PdfExportService exportService;

  setUp(() async {
    testRoot = await Directory.systemTemp.createTemp('ged_export_test_');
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
    pdfium = pdfium_lib.getPdfium();
    pdfium.FPDF_InitLibrary();

    exportService = PdfExportService(
      storageService: storageService,
      documentRepository: repository,
      pdfium: pdfium,
      idGenerator: () => 'exp-1',
    );
  });

  tearDown(() async {
    await db.close();
    if (await testRoot.exists()) {
      await testRoot.delete(recursive: true);
    }
  });

  test('exports text, date, checkmark, and signature across 2 pages while preserving original',
      () async {
    final dirs = await storageService.initialize();
    final originalPath = p.join(dirs.originalPdfs.path, 'orig.pdf');
    final originalFile = await _createTwoPagePdf(pdfium, originalPath);
    final originalBytesBefore = await originalFile.readAsBytes();

    final sigImage = img.Image(width: 80, height: 40, numChannels: 4);
    for (var x = 10; x < 70; x++) {
      sigImage.setPixelRgba(x, 20, 36, 92, 72, 255);
    }
    final sigPath = p.join(dirs.signatures.path, 'sig.png');
    await File(sigPath).writeAsBytes(img.encodePng(sigImage));

    final now = DateTime.now();
    final doc = DocumentItem(
      id: 'doc-1',
      title: 'Two Page Form',
      originalFilePath: originalPath,
      pageCount: 2,
      fileSizeBytes: originalBytesBefore.length,
      createdAt: now,
      updatedAt: now,
    );
    await repository.save(doc);

    final updated = await exportService.exportEditedPdf(
      document: doc,
      elements: [
        const EditorElement(
          id: 'e1',
          pageIndex: 0,
          x: 72,
          y: 120,
          width: 220,
          height: 30,
          type: EditorElementType.text,
          text: 'Signed by GED',
          fontSize: 18,
        ),
        EditorElement(
          id: 'e2',
          pageIndex: 0,
          x: 72,
          y: 220,
          width: 160,
          height: 60,
          type: EditorElementType.drawnSignature,
          imagePath: sigPath,
        ),
        const EditorElement(
          id: 'e3',
          pageIndex: 1,
          x: 72,
          y: 140,
          width: 140,
          height: 28,
          type: EditorElementType.date,
          text: 'Dec 21, 2026',
          fontSize: 14,
        ),
        const EditorElement(
          id: 'e4',
          pageIndex: 1,
          x: 240,
          y: 140,
          width: 32,
          height: 32,
          type: EditorElementType.checkmark,
          colorValue: 0xFF245C48,
        ),
      ],
    );

    // 1. Original PDF is completely unchanged.
    expect(await originalFile.readAsBytes(), originalBytesBefore);

    // 2. Edited PDF saved separately & Drift updated.
    expect(updated.editedFilePath, isNotNull);
    expect(updated.editedFilePath, isNot(originalPath));
    expect(updated.status, DocumentStatus.edited);
    expect(updated.originalFilePath, originalPath);
    expect(await File(updated.editedFilePath!).exists(), isTrue);

    final persisted = await repository.getById('doc-1');
    expect(persisted?.editedFilePath, updated.editedFilePath);
    expect(persisted?.status, DocumentStatus.edited);

    // 3. Reopen exported PDF with PDFium and verify inserted content!
    final page1Text = _extractTextFromPage(pdfium, updated.editedFilePath!, 0);
    final page2Text = _extractTextFromPage(pdfium, updated.editedFilePath!, 1);
    expect(page1Text, contains('Signed by GED'));
    expect(page2Text, contains('Dec 21, 2026'));
  });
}

