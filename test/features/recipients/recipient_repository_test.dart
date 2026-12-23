import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ged/core/database/app_database.dart';
import 'package:ged/features/recipients/data/repositories/drift_recipient_repository.dart';
import 'package:ged/features/recipients/domain/models/recipient.dart';
import 'package:ged/features/recipients/domain/utils/recipient_validator.dart';
import 'package:path/path.dart' as p;

void main() {
  group('RecipientValidator', () {
    test('requires name and at least one of email or phone', () {
      final emptyAll = RecipientValidator.validateAll(name: '');
      expect(emptyAll.isValid, isFalse);
      expect(emptyAll.nameError, isNotNull);
      expect(emptyAll.contactMissingError, isNotNull);

      final emailOnly = RecipientValidator.validateAll(
        name: 'Maria Silva',
        email: 'maria@example.com',
      );
      expect(emailOnly.isValid, isTrue);

      final phoneOnly = RecipientValidator.validateAll(
        name: 'Joao Costa',
        phone: '+351 912 345 678',
      );
      expect(phoneOnly.isValid, isTrue);

      final badEmail = RecipientValidator.validateAll(
        name: 'Bad Email',
        email: 'not-an-email',
      );
      expect(badEmail.isValid, isFalse);
      expect(badEmail.emailError, isNotNull);

      final badPhone = RecipientValidator.validateAll(
        name: 'Bad Phone',
        phone: '123',
      );
      expect(badPhone.isValid, isFalse);
      expect(badPhone.phoneError, isNotNull);
    });
  });

  group('DriftRecipientRepository', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('ged_recipients_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('supports create, edit, search, sort, delete, and persists across reopen',
        () async {
      final dbFile = File(p.join(tempDir.path, 'ged_test.sqlite'));
      var db = AppDatabase(NativeDatabase(dbFile));
      var repo = DriftRecipientRepository(db);

      final t0 = DateTime(2026, 12, 20, 10);
      final t1 = DateTime(2026, 12, 21, 14);

      final alice = Recipient(
        id: 'r-alice',
        displayName: 'Alice Martins',
        channel: RecipientChannel.email,
        email: 'alice@example.com',
        preferredEmailApp: PreferredEmailApp.gmail,
        createdAt: t0,
        updatedAt: t0,
      );
      final bruno = Recipient(
        id: 'r-bruno',
        displayName: 'Bruno Sousa',
        channel: RecipientChannel.whatsapp,
        phone: '+351910111222',
        createdAt: t0,
        updatedAt: t0,
      );

      await repo.save(alice);
      await repo.save(bruno);

      // Search by email and phone
      final emailHits = await repo.watchAll(query: 'gmail').first;
      expect(emailHits, isEmpty);
      final aliceHits = await repo.watchAll(query: 'alice@example').first;
      expect(aliceHits.map((r) => r.id), ['r-alice']);
      final phoneHits = await repo.watchAll(query: '910111').first;
      expect(phoneHits.map((r) => r.id), ['r-bruno']);

      // Edit Bruno to add email and mark confirmed share so he sorts first by recently used
      await repo.save(
        bruno.copyWith(
          displayName: 'Bruno Sousa-Lima',
          email: 'bruno@work.org',
          updatedAt: t0,
        ),
      );
      await repo.recordConfirmedShare('r-bruno', t1);

      final byName =
          await repo.watchAll(sortOrder: RecipientSortOrder.name).first;
      expect(byName.map((r) => r.id), ['r-alice', 'r-bruno']);

      final byRecent =
          await repo.watchAll(sortOrder: RecipientSortOrder.recentlyUsed).first;
      expect(byRecent.map((r) => r.id), ['r-bruno', 'r-alice']);

      // Close and reopen SQLite database file to verify durable persistence
      await db.close();

      db = AppDatabase(NativeDatabase(dbFile));
      repo = DriftRecipientRepository(db);

      final reopenedBruno = await repo.getById('r-bruno');
      expect(reopenedBruno, isNotNull);
      expect(reopenedBruno!.displayName, 'Bruno Sousa-Lima');
      expect(reopenedBruno.email, 'bruno@work.org');
      expect(reopenedBruno.phone, '+351910111222');
      expect(reopenedBruno.shareCount, 1);
      expect(reopenedBruno.lastSharedAt, t1);

      final reopenedAlice = await repo.getById('r-alice');
      expect(reopenedAlice?.preferredEmailApp, PreferredEmailApp.gmail);

      // Delete Alice
      await repo.deleteById('r-alice');
      expect(await repo.getById('r-alice'), isNull);

      await db.close();
    });
  });
}

