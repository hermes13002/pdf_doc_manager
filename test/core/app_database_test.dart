import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ged/core/database/app_database.dart';
import 'package:ged/core/utils/id_generator.dart';
import 'package:ged/features/documents/data/repositories/drift_document_repository.dart';
import 'package:ged/features/documents/domain/models/document_item.dart';
import 'package:ged/features/personal_profile/data/repositories/drift_user_profile_repository.dart';
import 'package:ged/features/personal_profile/domain/models/user_profile.dart';
import 'package:ged/features/recipients/data/repositories/drift_recipient_repository.dart';
import 'package:ged/features/recipients/domain/models/recipient.dart';
import 'package:ged/features/sharing/data/repositories/drift_share_history_repository.dart';
import 'package:ged/features/sharing/domain/models/share_record.dart';
import 'package:ged/features/signatures/data/repositories/drift_signature_repository.dart';
import 'package:ged/features/signatures/domain/models/saved_signature.dart';

void main() {
  late AppDatabase db;
  late DriftDocumentRepository documentRepo;
  late DriftRecipientRepository recipientRepo;
  late DriftSignatureRepository signatureRepo;
  late DriftShareHistoryRepository shareRepo;
  late DriftUserProfileRepository profileRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    documentRepo = DriftDocumentRepository(db);
    recipientRepo = DriftRecipientRepository(db);
    signatureRepo = DriftSignatureRepository(db);
    shareRepo = DriftShareHistoryRepository(db);
    profileRepo = DriftUserProfileRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('persists and searches documents', () async {
    final now = DateTime.now();
    final doc = DocumentItem(
      id: IdGenerator.next(),
      title: 'Rental Agreement',
      originalFilePath: '/pdfs/originals/rental.pdf',
      pageCount: 4,
      fileSizeBytes: 204800,
      status: DocumentStatus.edited,
      createdAt: now,
      updatedAt: now,
    );

    await documentRepo.save(doc);

    final loaded = await documentRepo.getById(doc.id);
    expect(loaded, isNotNull);
    expect(loaded!.title, 'Rental Agreement');
    expect(loaded.status, DocumentStatus.edited);

    final matches = await documentRepo.watchAll(query: 'rental').first;
    expect(matches, hasLength(1));

    final noMatches = await documentRepo.watchAll(query: 'invoice').first;
    expect(noMatches, isEmpty);

    await documentRepo.saveDraftAnnotations(doc.id, '[{"id":"draft-1"}]');
    await documentRepo.saveFormSession(doc.id, '{"fields":[]}');
    final withDraft = await documentRepo.getById(doc.id);
    expect(withDraft!.annotationsJson, '[{"id":"draft-1"}]');
    expect(withDraft.formSessionJson, '{"fields":[]}');
    expect(withDraft.originalFilePath, doc.originalFilePath);
    expect(withDraft.status, DocumentStatus.edited);
  });

  test('persists and clears user profile with custom fields', () async {
    expect((await profileRepo.getProfile()).isEmpty, isTrue);

    await profileRepo.saveProfile(
      const UserProfile(
        firstName: 'Ada',
        lastName: 'Byron',
        email: 'ada@veloleaf.app',
        gender: 'Female',
        customFields: [
          CustomProfileField(
            id: 'c1',
            label: 'Company',
            value: 'Analytical Labs',
          ),
        ],
      ),
    );

    final loaded = await profileRepo.getProfile();
    expect(loaded.firstName, 'Ada');
    expect(loaded.effectiveFullName, 'Ada Byron');
    expect(loaded.gender, 'Female');
    expect(loaded.customFields, hasLength(1));
    expect(loaded.customFields.first.label, 'Company');
    expect(loaded.autofillEnabled, isTrue);
    expect(loaded.onboardingCompleted, isFalse);

    await profileRepo.completeOnboarding(loaded);
    final onboarded = await profileRepo.getProfile();
    expect(onboarded.onboardingCompleted, isTrue);
    expect(onboarded.reminderDismissedAt, isNotNull);

    await profileRepo.setAutofillEnabled(false);
    expect((await profileRepo.getProfile()).autofillEnabled, isFalse);

    await profileRepo.clearProfile();
    final cleared = await profileRepo.getProfile();
    expect(cleared.isEmpty, isTrue);
    // Clearing info keeps onboarding marked complete so users don't get sent back.
    expect(cleared.onboardingCompleted, isTrue);
  });

  test('persists recipients, signatures, and share history with foreign keys',
      () async {
    final now = DateTime.now();
    final docId = IdGenerator.next();
    final recipientId = IdGenerator.next();

    await documentRepo.save(
      DocumentItem(
        id: docId,
        title: 'Consent Form',
        originalFilePath: '/pdfs/originals/consent.pdf',
        createdAt: now,
        updatedAt: now,
      ),
    );

    await recipientRepo.save(
      Recipient(
        id: recipientId,
        displayName: 'Maria Silva',
        channel: RecipientChannel.whatsapp,
        contactValue: '+351910000000',
        isFavorite: true,
        createdAt: now,
        updatedAt: now,
      ),
    );

    await signatureRepo.save(
      SavedSignature(
        id: IdGenerator.next(),
        label: 'Main Signature',
        imagePath: '/signatures/main.png',
        isDefault: true,
        createdAt: now,
        updatedAt: now,
      ),
    );

    await shareRepo.record(
      ShareRecord(
        id: IdGenerator.next(),
        documentId: docId,
        recipientId: recipientId,
        channel: ShareChannel.whatsapp,
        recipientSnapshot: 'Maria Silva (+351910000000)',
        sharedFilePath: '/pdfs/exported/consent_signed.pdf',
        sharedAt: now,
      ),
    );

    final signatures = await signatureRepo.watchAll().first;
    expect(signatures, hasLength(1));
    expect(signatures.first.isDefault, isTrue);

    final historyBeforeDelete = await shareRepo.watchForDocument(docId).first;
    expect(historyBeforeDelete, hasLength(1));
    expect(historyBeforeDelete.first.recipientId, recipientId);

    // Deleting recipient sets share_history.recipient_id to null while keeping snapshot.
    await recipientRepo.deleteById(recipientId);
    final historyAfterRecipientDelete =
        await shareRepo.watchForDocument(docId).first;
    expect(historyAfterRecipientDelete, hasLength(1));
    expect(historyAfterRecipientDelete.first.recipientId, isNull);
    expect(
      historyAfterRecipientDelete.first.recipientSnapshot,
      'Maria Silva (+351910000000)',
    );

    // Deleting document cascades and removes share history.
    await documentRepo.deleteById(docId);
    final historyAfterDocDelete = await shareRepo.watchForDocument(docId).first;
    expect(historyAfterDocDelete, isEmpty);
  });
}

