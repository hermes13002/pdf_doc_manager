import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ged/app/app.dart';
import 'package:ged/core/database/app_database.dart';
import 'package:ged/core/providers/core_providers.dart';
import 'package:ged/core/storage/local_storage_service.dart';
import 'package:ged/features/personal_profile/data/repositories/drift_user_profile_repository.dart';
import 'package:ged/features/personal_profile/domain/models/user_profile.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tempRoot;
  late AppDatabase db;
  late LocalStorageService storageService;
  late DriftUserProfileRepository profileRepo;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('ged_onboarding_test_');
    final docsDir = Directory(p.join(tempRoot.path, 'docs'));
    final tempDir = Directory(p.join(tempRoot.path, 'temp'));
    await docsDir.create(recursive: true);
    await tempDir.create(recursive: true);

    db = AppDatabase(NativeDatabase.memory());
    profileRepo = DriftUserProfileRepository(db);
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

  testWidgets('skipping welcome lands on clean Home and does not re-show welcome',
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

    expect(find.text('Set up My Info'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Ready to sign?'), findsOneWidget);
    expect(find.text('Save your details for forms'), findsNothing);

    final stored = await profileRepo.getProfile();
    expect(stored.onboardingCompleted, isTrue);
    expect(stored.reminderDismissedAt, isNotNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('Home reminder card appears after cooldown and dismisses cleanly',
      (tester) async {
    await profileRepo.saveProfile(
      UserProfile(
        firstName: 'Ada',
        lastName: 'Byron',
        onboardingCompleted: true,
        reminderDismissedAt: DateTime.now().subtract(const Duration(days: 8)),
      ),
    );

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

    // Skips welcome straight to Home with reminder showing 2 of 6 saved.
    expect(find.text('Set up My Info'), findsNothing);
    expect(find.text('Finish My Info (2 of 6 saved)'), findsOneWidget);
    expect(
      find.text('Missing: Email, Phone, Date of birth, Gender'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Dismiss reminder'));
    await tester.pumpAndSettle();

    expect(find.text('Finish My Info (2 of 6 saved)'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
