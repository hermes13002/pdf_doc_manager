import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ged/core/database/app_database.dart';
import 'package:ged/core/errors/app_exception.dart';
import 'package:ged/core/storage/local_storage_service.dart';
import 'package:ged/features/documents/data/repositories/drift_document_repository.dart';
import 'package:ged/features/documents/data/services/pdf_import_service.dart';
import 'package:ged/features/documents/domain/models/document_item.dart';
import 'package:ged/features/documents/domain/models/picked_pdf_source.dart';
import 'package:path/path.dart' as p;

class _FakePickedPdf implements PickedPdfSource {
  _FakePickedPdf({
    required this.name,
    required this.bytes,
    this.extension,
    int? sizeBytes,
  }) : _sizeBytes = sizeBytes ?? bytes.length;

  @override
  final String name;
  final Uint8List bytes;
  @override
  final String? extension;
  final int? _sizeBytes;

  @override
  int? get sizeBytes => _sizeBytes;

  @override
  Stream<Uint8List> openReadStream() async* {
    if (bytes.isEmpty) {
      return;
    }
    // Emit in small chunks to verify streaming header inspection works across chunks.
    const chunkSize = 3;
    for (var i = 0; i < bytes.length; i += chunkSize) {
      final end = (i + chunkSize < bytes.length) ? i + chunkSize : bytes.length;
      yield Uint8List.sublistView(bytes, i, end);
    }
  }
}

Uint8List _validPdfBytes([String body = 'sample content']) {
  return Uint8List.fromList(utf8.encode('%PDF-1.7\n$body\n%%EOF\n'));
}

void main() {
  late Directory testRoot;
  late LocalStorageService storageService;
  late AppDatabase db;
  late DriftDocumentRepository repository;
  late int idCounter;
  late PdfImportService service;

  setUp(() async {
    testRoot = await Directory.systemTemp.createTemp('ged_import_test_');
    final docsDir = Directory(p.join(testRoot.path, 'docs'));
    final tempDir = Directory(p.join(testRoot.path, 'temp'));
    await docsDir.create(recursive: true);
    await tempDir.create(recursive: true);

    storageService = LocalStorageService(
      documentsDirProvider: () async => docsDir,
      tempDirProvider: () async => tempDir,
    );
    db = AppDatabase(NativeDatabase.memory());
    repository = DriftDocumentRepository(db);
    idCounter = 0;
    service = PdfImportService(
      storageService: storageService,
      documentRepository: repository,
      idGenerator: () => 'doc-${++idCounter}',
    );
  });

  tearDown(() async {
    await db.close();
    if (await testRoot.exists()) {
      await testRoot.delete(recursive: true);
    }
  });

  test('imports valid PDF, copies into private directory, and persists metadata',
      () async {
    final sourceBytes = _validPdfBytes('Lease agreement body');
    final picked = _FakePickedPdf(
      name: 'Lease Agreement.pdf',
      extension: 'pdf',
      bytes: sourceBytes,
    );

    final doc = await service.importPickedPdf(picked);

    expect(doc.id, 'doc-1');
    expect(doc.title, 'Lease Agreement');
    expect(doc.fileSizeBytes, sourceBytes.length);
    expect(doc.status, DocumentStatus.original);
    expect(doc.originalFilePath, contains(p.join('pdfs', 'originals')));
    expect(doc.originalFilePath, endsWith('doc-1.pdf'));

    final copiedFile = File(doc.originalFilePath);
    expect(await copiedFile.exists(), isTrue);
    expect(await copiedFile.readAsBytes(), sourceBytes);

    final persisted = await repository.getById(doc.id);
    expect(persisted, isNotNull);
    expect(persisted!.title, 'Lease Agreement');
    expect(await service.fileExists(persisted.originalFilePath), isTrue);
  });

  test('handles duplicate display filenames without overwriting existing files',
      () async {
    final first = await service.importPickedPdf(
      _FakePickedPdf(
        name: 'Contract.pdf',
        extension: 'pdf',
        bytes: _validPdfBytes('version 1'),
      ),
    );
    final second = await service.importPickedPdf(
      _FakePickedPdf(
        name: 'Contract.pdf',
        extension: 'pdf',
        bytes: _validPdfBytes('version 2 longer'),
      ),
    );

    expect(first.title, 'Contract');
    expect(second.title, 'Contract');
    expect(first.id, isNot(second.id));
    expect(first.originalFilePath, isNot(second.originalFilePath));

    expect(
      utf8.decode(await File(first.originalFilePath).readAsBytes()),
      contains('version 1'),
    );
    expect(
      utf8.decode(await File(second.originalFilePath).readAsBytes()),
      contains('version 2 longer'),
    );

    final allDocs = await repository.watchAll().first;
    expect(allDocs, hasLength(2));
  });

  test('rejects non-PDF extension and leaves storage clean', () async {
    await expectLater(
      service.importPickedPdf(
        _FakePickedPdf(
          name: 'photo.jpg',
          extension: 'jpg',
          bytes: Uint8List.fromList([0xFF, 0xD8, 0xFF]),
        ),
      ),
      throwsA(isA<StorageException>()),
    );

    final dirs = await storageService.initialize();
    expect(await dirs.originalPdfs.list().toList(), isEmpty);
    expect(await dirs.temp.list().toList(), isEmpty);
    expect(await repository.watchAll().first, isEmpty);
  });

  test('rejects empty files and disguised non-PDF files', () async {
    await expectLater(
      service.importPickedPdf(
        _FakePickedPdf(
          name: 'empty.pdf',
          extension: 'pdf',
          bytes: Uint8List(0),
        ),
      ),
      throwsA(isA<StorageException>()),
    );

    await expectLater(
      service.importPickedPdf(
        _FakePickedPdf(
          name: 'fake.pdf',
          extension: 'pdf',
          bytes: Uint8List.fromList(utf8.encode('NOT A REAL PDF FILE')),
        ),
      ),
      throwsA(isA<StorageException>()),
    );

    final dirs = await storageService.initialize();
    expect(await dirs.originalPdfs.list().toList(), isEmpty);
    expect(await dirs.temp.list().toList(), isEmpty);
  });

  test('search and markOpened update recent order and page count', () async {
    final first = await service.importPickedPdf(
      _FakePickedPdf(
        name: 'Alpha Form.pdf',
        extension: 'pdf',
        bytes: _validPdfBytes('alpha'),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final second = await service.importPickedPdf(
      _FakePickedPdf(
        name: 'Beta Receipt.pdf',
        extension: 'pdf',
        bytes: _validPdfBytes('beta'),
      ),
    );

    final betaMatches = await repository.watchAll(query: 'receipt').first;
    expect(betaMatches.map((d) => d.id), [second.id]);

    await Future<void>.delayed(const Duration(milliseconds: 20));
    await repository.markOpened(first.id, pageCount: 7);

    final updatedFirst = await repository.getById(first.id);
    expect(updatedFirst?.pageCount, 7);

    final recent = await repository.watchRecent(limit: 5).first;
    expect(recent.first.id, first.id);
  });

  test('fileExists returns false when imported file is deleted', () async {
    final doc = await service.importPickedPdf(
      _FakePickedPdf(
        name: 'Disappearing.pdf',
        extension: 'pdf',
        bytes: _validPdfBytes(),
      ),
    );

    await File(doc.originalFilePath).delete();
    expect(await service.fileExists(doc.originalFilePath), isFalse);
  });
}

