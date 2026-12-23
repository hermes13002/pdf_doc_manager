import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ged/core/database/app_database.dart';
import 'package:ged/core/errors/app_exception.dart';
import 'package:ged/core/storage/local_storage_service.dart';
import 'package:ged/features/signatures/data/repositories/drift_signature_repository.dart';
import 'package:ged/features/signatures/data/services/signature_storage_service.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

Uint8List _sampleSignaturePng() {
  final canvas = img.Image(width: 200, height: 100, numChannels: 4);
  // Transparent background with a dark stroke in the middle.
  for (var x = 60; x <= 140; x++) {
    canvas.setPixelRgba(x, 50, 30, 30, 30, 255);
    canvas.setPixelRgba(x, 51, 30, 30, 30, 255);
  }
  return img.encodePng(canvas);
}

void main() {
  late Directory testRoot;
  late AppDatabase db;
  late LocalStorageService storageService;
  late DriftSignatureRepository repository;
  late int idCounter;
  late SignatureStorageService service;

  setUp(() async {
    testRoot = await Directory.systemTemp.createTemp('ged_sig_test_');
    final docsDir = Directory(p.join(testRoot.path, 'docs'));
    final tempDir = Directory(p.join(testRoot.path, 'temp'));
    await docsDir.create(recursive: true);
    await tempDir.create(recursive: true);

    db = AppDatabase(NativeDatabase.memory());
    storageService = LocalStorageService(
      documentsDirProvider: () async => docsDir,
      tempDirProvider: () async => tempDir,
    );
    repository = DriftSignatureRepository(db);
    idCounter = 0;
    service = SignatureStorageService(
      storageService: storageService,
      signatureRepository: repository,
      idGenerator: () => 'sig-${++idCounter}',
    );
  });

  tearDown(() async {
    await db.close();
    if (await testRoot.exists()) {
      await testRoot.delete(recursive: true);
    }
  });

  test('saves drawn signature, trims empty space, preserves PNG alpha, and persists',
      () async {
    final saved = await service.saveDrawnSignature(
      pngBytes: _sampleSignaturePng(),
      label: 'Primary',
    );

    expect(saved.id, 'sig-1');
    expect(saved.label, 'Primary');

    final file = File(saved.imagePath);
    expect(await file.exists(), isTrue);

    final decoded = img.decodePng(await file.readAsBytes());
    expect(decoded, isNotNull);
    // Trimmed width/height should be strictly smaller than original 200x100.
    expect(decoded!.width, lessThan(200));
    expect(decoded.height, lessThan(100));
    // Corner pixel remains transparent.
    expect(decoded.getPixel(0, 0).a.toInt(), 0);

    final all = await repository.watchAll().first;
    expect(all, hasLength(1));
    expect(all.first.id, 'sig-1');
  });

  test('imports duplicate signatures without overwriting existing files',
      () async {
    final first = await service.importSignatureBytes(
      rawBytes: _sampleSignaturePng(),
      label: 'Work',
    );
    final second = await service.importSignatureBytes(
      rawBytes: _sampleSignaturePng(),
      label: 'Work',
    );

    expect(first.imagePath, isNot(second.imagePath));
    expect(await File(first.imagePath).exists(), isTrue);
    expect(await File(second.imagePath).exists(), isTrue);
  });

  test('rejects invalid image bytes and deletes signature cleanly', () async {
    await expectLater(
      service.importSignatureBytes(
        rawBytes: Uint8List.fromList([1, 2, 3, 4]),
        label: 'Bad',
      ),
      throwsA(isA<StorageException>()),
    );

    final saved = await service.saveDrawnSignature(
      pngBytes: _sampleSignaturePng(),
      label: 'Temp',
    );
    await service.deleteSignature(saved);
    expect(await File(saved.imagePath).exists(), isFalse);
    expect(await repository.watchAll().first, isEmpty);
  });
}

