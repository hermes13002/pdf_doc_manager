import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ged/core/storage/local_storage_service.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory testRoot;
  late LocalStorageService service;

  setUp(() async {
    testRoot = await Directory.systemTemp.createTemp('ged_storage_test_');
    final docsDir = Directory(p.join(testRoot.path, 'docs'));
    final tempDir = Directory(p.join(testRoot.path, 'temp'));
    await docsDir.create(recursive: true);
    await tempDir.create(recursive: true);

    service = LocalStorageService(
      documentsDirProvider: () async => docsDir,
      tempDirProvider: () async => tempDir,
    );
  });

  tearDown(() async {
    if (await testRoot.exists()) {
      await testRoot.delete(recursive: true);
    }
  });

  test('initializes all required storage directories', () async {
    final dirs = await service.initialize();

    for (final dir in dirs.all) {
      expect(await dir.exists(), isTrue, reason: '${dir.path} should exist');
    }

    expect(dirs.originalPdfs.path, contains(p.join('pdfs', 'originals')));
    expect(dirs.editedPdfs.path, contains(p.join('pdfs', 'edited')));
    expect(dirs.exportedPdfs.path, contains(p.join('pdfs', 'exported')));
    expect(dirs.signatures.path, contains('signatures'));
    expect(dirs.thumbnails.path, contains('thumbnails'));
    expect(dirs.temp.path, contains('ged_temp'));
  });

  test('calculates total usage and clears temp files', () async {
    final dirs = await service.initialize();
    final samplePdf = File(p.join(dirs.originalPdfs.path, 'sample.pdf'));
    final tempFile = File(p.join(dirs.temp.path, 'draft.tmp'));

    await samplePdf.writeAsBytes([1, 2, 3, 4, 5]);
    await tempFile.writeAsBytes([1, 2, 3]);

    expect(await service.calculateTotalSizeBytes(), 8);

    await service.clearTempFiles();
    expect(await tempFile.exists(), isFalse);
    expect(await samplePdf.exists(), isTrue);
    expect(await service.calculateTotalSizeBytes(), 5);
  });
}

