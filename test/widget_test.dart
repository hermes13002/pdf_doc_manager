import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ged/app/app.dart';
import 'package:ged/core/database/app_database.dart';
import 'package:ged/core/providers/core_providers.dart';
import 'package:ged/core/storage/local_storage_service.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tempRoot;
  late AppDatabase db;
  late LocalStorageService storageService;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('ged_widget_test_');
    final docsDir = Directory(p.join(tempRoot.path, 'docs'));
    final tempDir = Directory(p.join(tempRoot.path, 'temp'));
    await docsDir.create(recursive: true);
    await tempDir.create(recursive: true);

    db = AppDatabase(NativeDatabase.memory());
    storageService = LocalStorageService(
      documentsDirProvider: () async => docsDir,
      tempDirProvider: () async => tempDir,
    );
  });

  tearDown(() async {
    await db.close();
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  testWidgets('renders Home and navigates across all 4 bottom nav tabs',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          localStorageServiceProvider.overrideWithValue(storageService),
        ],
        child: const GedApp(),
      ),
    );
    await tester.pumpAndSettle();

    // First launch presents the one-time skippable My Info setup screen.
    expect(find.text('Set up My Info'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'First name'),
      'Ada',
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(ChoiceChip, 'Female'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(ChoiceChip, 'Female'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save & continue'));
    await tester.pumpAndSettle();

    // Home screen content (clean after first entry, personalized greeting).
    expect(find.textContaining('Ada'), findsOneWidget);
    expect(find.text('Save your details for forms'), findsNothing);
    expect(find.text('Finish My Info'), findsNothing);
    expect(find.text('Ready to sign?'), findsOneWidget);
    expect(find.text('Open PDF'), findsOneWidget);
    expect(find.text('My Documents'), findsOneWidget);
    expect(find.text('Saved Contacts'), findsOneWidget);
    expect(find.text('My Signatures'), findsOneWidget);
    expect(find.text('Recently Edited'), findsOneWidget);
    expect(find.text('No recent documents yet'), findsOneWidget);

    // Navigate to Documents tab
    await tester.tap(find.widgetWithText(NavigationDestination, 'Documents'));
    await tester.pumpAndSettle();
    expect(find.text('Your library is empty'), findsOneWidget);

    // Navigate to Contacts tab
    await tester.tap(find.widgetWithText(NavigationDestination, 'Contacts'));
    await tester.pumpAndSettle();
    expect(find.text('No saved contacts yet'), findsOneWidget);

    // Navigate to Settings tab
    await tester.tap(find.widgetWithText(NavigationDestination, 'Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Theme preference'), findsOneWidget);
    expect(find.text('My Info'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('About VeloLeaf'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Local storage'), findsOneWidget);
    expect(find.text('Privacy'), findsOneWidget);
    expect(find.text('About VeloLeaf'), findsOneWidget);

    // Return to Home and open My Signatures secondary route
    await tester.tap(find.widgetWithText(NavigationDestination, 'Home'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('My Signatures'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Signatures'));
    await tester.pumpAndSettle();
    expect(find.text('No saved signatures yet'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
