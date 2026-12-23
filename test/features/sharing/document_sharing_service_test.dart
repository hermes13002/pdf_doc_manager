import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ged/core/database/app_database.dart';
import 'package:ged/core/errors/app_exception.dart';
import 'package:ged/core/storage/local_storage_service.dart';
import 'package:ged/features/documents/data/repositories/drift_document_repository.dart';
import 'package:ged/features/documents/domain/models/document_item.dart';
import 'package:ged/features/recipients/data/repositories/drift_recipient_repository.dart';
import 'package:ged/features/recipients/domain/models/recipient.dart';
import 'package:ged/features/sharing/data/repositories/drift_share_history_repository.dart';
import 'package:ged/features/sharing/data/services/document_sharing_service.dart';
import 'package:ged/features/sharing/domain/models/share_record.dart';
import 'package:ged/features/sharing/domain/services/platform_share_launcher.dart';
import 'package:path/path.dart' as p;

class _FakeShareLauncher implements PlatformShareLauncher {
  PlatformShareOutcome nextOutcome = PlatformShareOutcome.launchedOrCompleted;
  Object? nextError;
  final List<PlatformShareRequest> requests = [];

  @override
  Future<PlatformShareOutcome> sharePdf(PlatformShareRequest request) async {
    requests.add(request);
    if (nextError != null) {
      throw nextError!;
    }
    return nextOutcome;
  }
}

void main() {
  late Directory testRoot;
  late AppDatabase db;
  late LocalStorageService storageService;
  late DriftDocumentRepository documentRepo;
  late DriftRecipientRepository recipientRepo;
  late DriftShareHistoryRepository historyRepo;
  late _FakeShareLauncher launcher;
  late int idCounter;
  late DocumentSharingService sharingService;

  setUp(() async {
    testRoot = await Directory.systemTemp.createTemp('ged_sharing_test_');
    final docsDir = Directory(p.join(testRoot.path, 'docs'));
    final tempDir = Directory(p.join(testRoot.path, 'temp'));
    await docsDir.create(recursive: true);
    await tempDir.create(recursive: true);

    db = AppDatabase(NativeDatabase.memory());
    storageService = LocalStorageService(
      documentsDirProvider: () async => docsDir,
      tempDirProvider: () async => tempDir,
    );
    documentRepo = DriftDocumentRepository(db);
    recipientRepo = DriftRecipientRepository(db);
    historyRepo = DriftShareHistoryRepository(db);
    launcher = _FakeShareLauncher();
    idCounter = 0;

    sharingService = DocumentSharingService(
      storageService: storageService,
      shareHistoryRepository: historyRepo,
      recipientRepository: recipientRepo,
      shareLauncher: launcher,
      idGenerator: () => 'share-${++idCounter}',
    );
  });

  tearDown(() async {
    await db.close();
    if (await testRoot.exists()) {
      await testRoot.delete(recursive: true);
    }
  });

  Future<DocumentItem> seedDocument({bool withEdited = true}) async {
    final dirs = await storageService.initialize();
    final origFile = File(p.join(dirs.originalPdfs.path, 'orig.pdf'));
    await origFile.writeAsString('%PDF-1.7 original');

    String? editedPath;
    if (withEdited) {
      final editedFile = File(p.join(dirs.editedPdfs.path, 'edited.pdf'));
      await editedFile.writeAsString('%PDF-1.7 edited signed');
      editedPath = editedFile.path;
    }

    final now = DateTime(2026, 12, 21, 12);
    final doc = DocumentItem(
      id: 'doc-1',
      title: 'Lease Contract',
      originalFilePath: origFile.path,
      editedFilePath: editedPath,
      status: withEdited ? DocumentStatus.edited : DocumentStatus.original,
      createdAt: now,
      updatedAt: now,
    );
    await documentRepo.save(doc);
    return doc;
  }

  test('shares edited PDF by default with application/pdf MIME and readable filename',
      () async {
    final doc = await seedDocument(withEdited: true);

    final result = await sharingService.shareDocument(
      document: doc,
      message: 'Signed lease attached.',
    );

    expect(result.needsUserConfirmation, isTrue);
    expect(result.record.documentVersion, SharedDocumentVersion.edited);
    expect(result.record.status, ShareStatus.prepared);
    expect(launcher.requests, hasLength(1));

    final req = launcher.requests.single;
    expect(req.mimeType, 'application/pdf');
    expect(req.fileName, 'Lease Contract (Edited).pdf');
    expect(req.text, 'Signed lease attached.');
    expect(await File(req.filePath).readAsString(), '%PDF-1.7 edited signed');

    // Explicit override to share original copy
    final origResult = await sharingService.shareDocument(
      document: doc,
      version: SharedDocumentVersion.original,
    );
    expect(origResult.record.documentVersion, SharedDocumentVersion.original);
    expect(launcher.requests.last.fileName, 'Lease Contract.pdf');
    expect(
      await File(launcher.requests.last.filePath).readAsString(),
      '%PDF-1.7 original',
    );
  });

  test('shares original PDF when no edited version exists and handles missing files',
      () async {
    final doc = await seedDocument(withEdited: false);

    final result = await sharingService.shareDocument(document: doc);
    expect(result.record.documentVersion, SharedDocumentVersion.original);
    expect(launcher.requests.single.fileName, 'Lease Contract.pdf');

    await File(doc.originalFilePath).delete();
    await expectLater(
      sharingService.shareDocument(document: doc),
      throwsA(isA<StorageException>()),
    );
  });

  test(
      'only increments recipient shareCount upon explicit user confirmation, and preserves history after recipient deletion',
      () async {
    final doc = await seedDocument(withEdited: true);
    final now = DateTime(2026, 12, 21, 12);
    final recipient = Recipient(
      id: 'rec-1',
      displayName: 'Maria Silva',
      channel: RecipientChannel.whatsapp,
      phone: '+351910000000',
      createdAt: now,
      updatedAt: now,
    );
    await recipientRepo.save(recipient);

    // 1. Dismissed share sheet -> marked Cancelled, shareCount stays 0
    launcher.nextOutcome = PlatformShareOutcome.dismissed;
    final dismissed = await sharingService.shareDocument(
      document: doc,
      recipient: recipient,
    );
    expect(dismissed.needsUserConfirmation, isFalse);
    expect(dismissed.record.status, ShareStatus.cancelled);
    expect((await recipientRepo.getById('rec-1'))!.shareCount, 0);

    // 2. Launched share sheet, user does NOT confirm -> remains Prepared, shareCount stays 0
    launcher.nextOutcome = PlatformShareOutcome.launchedOrCompleted;
    final prepared = await sharingService.shareDocument(
      document: doc,
      recipient: recipient,
    );
    expect(prepared.needsUserConfirmation, isTrue);
    expect(prepared.record.status, ShareStatus.prepared);
    expect((await recipientRepo.getById('rec-1'))!.shareCount, 0);

    // 3. User explicitly confirms completion -> status becomes User confirmed, shareCount == 1
    await sharingService.confirmShareCompleted(prepared.record);
    final persistedRecord = await historyRepo.getById(prepared.record.id);
    expect(persistedRecord?.status, ShareStatus.userConfirmed);
    expect(persistedRecord?.confirmedAt, isNotNull);

    final updatedRecipient = await recipientRepo.getById('rec-1');
    expect(updatedRecipient?.shareCount, 1);
    expect(updatedRecipient?.lastSharedAt, isNotNull);

    // 4. Delete recipient -> document remains intact and history preserves snapshot!
    await recipientRepo.deleteById('rec-1');
    expect(await documentRepo.getById(doc.id), isNotNull);

    final historyAfterDelete = await historyRepo.watchForDocument(doc.id).first;
    expect(historyAfterDelete, hasLength(2));
    expect(historyAfterDelete.every((h) => h.recipientId == null), isTrue);
    expect(
      historyAfterDelete.first.recipientSnapshot,
      'Maria Silva (+351910000000)',
    );
  });

  test('marks history cancelled when platform share throws an error', () async {
    final doc = await seedDocument(withEdited: false);
    launcher.nextError = Exception('ActivityNotFoundException');

    await expectLater(
      sharingService.shareDocument(document: doc),
      throwsA(isA<StorageException>()),
    );

    final history = await historyRepo.watchForDocument(doc.id).first;
    expect(history, hasLength(1));
    expect(history.single.status, ShareStatus.cancelled);
  });
}

