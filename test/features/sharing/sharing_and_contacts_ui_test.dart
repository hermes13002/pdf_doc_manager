import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ged/core/database/app_database.dart';
import 'package:ged/core/providers/core_providers.dart';
import 'package:ged/core/storage/local_storage_service.dart';
import 'package:ged/core/theme/app_theme.dart';
import 'package:ged/features/documents/data/repositories/drift_document_repository.dart';
import 'package:ged/features/documents/domain/models/document_item.dart';
import 'package:ged/features/recipients/data/repositories/drift_recipient_repository.dart';
import 'package:ged/features/recipients/domain/models/recipient.dart';
import 'package:ged/features/recipients/presentation/screens/contacts_screen.dart';
import 'package:ged/features/sharing/domain/models/share_record.dart';
import 'package:ged/features/sharing/domain/services/platform_share_launcher.dart';
import 'package:ged/features/sharing/presentation/providers/sharing_providers.dart';
import 'package:ged/features/sharing/presentation/screens/sharing_screen.dart';
import 'package:ged/features/sharing/presentation/widgets/share_document_sheet.dart';
import 'package:path/path.dart' as p;

class _FakeShareLauncher implements PlatformShareLauncher {
  @override
  Future<PlatformShareOutcome> sharePdf(PlatformShareRequest request) async {
    return PlatformShareOutcome.launchedOrCompleted;
  }
}

void main() {
  late Directory testRoot;
  late AppDatabase db;
  late LocalStorageService storageService;
  late DriftDocumentRepository documentRepo;
  late DriftRecipientRepository recipientRepo;

  setUp(() async {
    testRoot = await Directory.systemTemp.createTemp('ged_m4_ui_test_');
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
  });

  tearDown(() async {
    await db.close();
    if (await testRoot.exists()) {
      await testRoot.delete(recursive: true);
    }
  });

  Widget wrap(Widget child) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        localStorageServiceProvider.overrideWithValue(storageService),
        platformShareLauncherProvider.overrideWithValue(_FakeShareLauncher()),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: child,
      ),
    );
  }

  testWidgets('Contacts screen supports adding, viewing, editing, and deleting a contact',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() async {
      tester.view.reset();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    await tester.pumpWidget(wrap(const ContactsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('No saved contacts yet'), findsOneWidget);

    // Open Add Contact screen
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    // Submit empty -> validation message shown
    await tester.ensureVisible(find.text('Save contact'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save contact'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a full name.'), findsOneWidget);
    expect(
      find.text('Please enter at least an email address or a phone number.'),
      findsOneWidget,
    );

    // Enter valid name + email only (phone optional)
    await tester.ensureVisible(find.widgetWithText(TextField, 'Full name *'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Full name *'),
      'Ana Ferreira',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Email address'),
      'ana@example.com',
    );
    await tester.ensureVisible(find.text('Save contact'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save contact'));
    await tester.pumpAndSettle();

    // Back on Contacts screen with new contact listed
    expect(find.text('Ana Ferreira'), findsOneWidget);
    expect(find.text('ana@example.com'), findsOneWidget);

    // Open detail screen, edit contact, then delete with confirmation
    await tester.tap(find.text('Ana Ferreira'));
    await tester.pumpAndSettle();
    expect(find.text('Contact Details'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit contact'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Contact'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Full name *'),
      'Ana Sofia Ferreira',
    );
    await tester.ensureVisible(find.text('Save changes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Ana Sofia Ferreira'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete contact'));
    await tester.pumpAndSettle();
    expect(find.text('Delete contact?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('No saved contacts yet'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets(
      'Share flow selects recipient, launches share, confirms completion, and renders Sharing History',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() async {
      tester.view.reset();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    final now = DateTime(2026, 12, 21, 15);
    final origFile = File(p.join(testRoot.path, 'invoice.pdf'));
    final editedFile = File(p.join(testRoot.path, 'invoice_edited.pdf'));
    await tester.runAsync(() async {
      await origFile.writeAsString('%PDF-1.7 orig');
      await editedFile.writeAsString('%PDF-1.7 edited');
    });

    final doc = DocumentItem(
      id: 'doc-99',
      title: 'Service Invoice',
      originalFilePath: origFile.path,
      editedFilePath: editedFile.path,
      status: DocumentStatus.edited,
      createdAt: now,
      updatedAt: now,
    );
    await documentRepo.save(doc);

    await recipientRepo.save(
      Recipient(
        id: 'rec-99',
        displayName: 'Carlos Mendes',
        channel: RecipientChannel.email,
        email: 'carlos@client.com',
        createdAt: now,
        updatedAt: now,
      ),
    );

    await tester.pumpWidget(
      wrap(
        Consumer(
          builder: (context, ref, _) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showShareDocumentFlow(context, ref, doc),
                child: const Text('Trigger Share'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Trigger Share'));
    await tester.pumpAndSettle();

    // Edited version selected by default, saved recipient visible
    expect(find.text('Edited (Recommended)'), findsOneWidget);
    expect(find.text('Carlos Mendes'), findsOneWidget);

    // Select Carlos Mendes
    await tester.tap(find.text('Carlos Mendes'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Continue to Share'));
    await tester.pumpAndSettle();

    // Mock Clipboard platform channel so sharing sheet doesn't hang in tests.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async => null);

    // Run share (contains real file I/O staging inside runAsync)
    await tester.runAsync(() async {
      await tester.tap(find.text('Continue to Share'));
      await tester.pump();
      for (var i = 0; i < 20; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump();
        if (find.text('Did you finish sharing?').evaluate().isNotEmpty) {
          break;
        }
      }
    });
    await tester.pumpAndSettle();

    // Post-return confirmation prompt appears
    expect(find.text('Did you finish sharing?'), findsOneWidget);
    await tester.tap(find.text('Yes, I shared it'));
    await tester.pumpAndSettle();

    // Verify recipient shareCount incremented to 1
    final updatedCarlos = await recipientRepo.getById('rec-99');
    expect(updatedCarlos?.shareCount, 1);

    // Render SharingScreen and verify 'User confirmed' status badge
    await tester.pumpWidget(wrap(const SharingScreen()));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    expect(find.text('Service Invoice'), findsOneWidget);
    expect(find.text(ShareStatus.userConfirmed.label), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}

