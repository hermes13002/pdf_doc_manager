import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ged/core/database/app_database.dart';
import 'package:ged/core/providers/core_providers.dart';
import 'package:ged/core/storage/local_storage_service.dart';
import 'package:ged/core/theme/app_theme.dart';
import 'package:ged/features/documents/data/repositories/drift_document_repository.dart';
import 'package:ged/features/documents/domain/models/document_item.dart';
import 'package:ged/features/pdf_viewer/presentation/providers/pdf_viewer_providers.dart';
import 'package:ged/features/pdf_viewer/presentation/screens/pdf_viewer_screen.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory testRoot;
  late AppDatabase db;
  late LocalStorageService storageService;
  late DriftDocumentRepository repository;

  setUp(() async {
    testRoot = await Directory.systemTemp.createTemp('ged_viewer_test_');
    final docsDir = Directory(p.join(testRoot.path, 'docs'));
    final tempDir = Directory(p.join(testRoot.path, 'temp'));
    await docsDir.create(recursive: true);
    await tempDir.create(recursive: true);

    db = AppDatabase(NativeDatabase.memory());
    repository = DriftDocumentRepository(db);
    storageService = LocalStorageService(
      documentsDirProvider: () async => docsDir,
      tempDirProvider: () async => tempDir,
    );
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
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: child,
      ),
    );
  }

  testWidgets('shows empty state when opened without a document ID',
      (tester) async {
    await tester.pumpWidget(wrap(const PdfViewerScreen()));
    await tester.pumpAndSettle();

    expect(find.text('No document selected'), findsOneWidget);
    expect(find.text('Open PDF'), findsNWidgets(2));
  });

  testWidgets('shows not found state when document ID does not exist',
      (tester) async {
    await tester.pumpWidget(wrap(const PdfViewerScreen(documentId: 'missing')));
    await tester.pumpAndSettle();

    expect(find.text('Document not found'), findsOneWidget);
    expect(find.text('Open another PDF'), findsOneWidget);
  });

  testWidgets('shows missing file state when local PDF file was removed',
      (tester) async {
    final now = DateTime.now();
    final missingPath = p.join(testRoot.path, 'does_not_exist.pdf');
    await repository.save(
      DocumentItem(
        id: 'deleted-doc',
        title: 'Removed Contract',
        originalFilePath: missingPath,
        fileSizeBytes: 1024,
        createdAt: now,
        updatedAt: now,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          localStorageServiceProvider.overrideWithValue(storageService),
          viewerFileExistsProvider(missingPath)
              .overrideWith((ref) async => false),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const PdfViewerScreen(documentId: 'deleted-doc'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PDF file is missing'), findsOneWidget);
    expect(find.text('Import another PDF'), findsOneWidget);
  });
}

