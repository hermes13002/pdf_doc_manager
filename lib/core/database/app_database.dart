import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/documents_table.dart';
import 'tables/recipients_table.dart';
import 'tables/saved_signatures_table.dart';
import 'tables/share_history_table.dart';
import 'tables/user_profile_table.dart';

part 'app_database.g.dart';

/// Central Drift SQLite database for GED.
@DriftDatabase(
  tables: [
    DocumentsTable,
    RecipientsTable,
    ShareHistoryTable,
    SavedSignaturesTable,
    UserProfileTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) async {
          await migrator.createAll();
        },
        onUpgrade: (migrator, from, to) async {
          if (from < 2) {
            await migrator.addColumn(recipientsTable, recipientsTable.email);
            await migrator.addColumn(recipientsTable, recipientsTable.phone);
            await migrator.addColumn(
              recipientsTable,
              recipientsTable.preferredEmailApp,
            );
            await migrator.addColumn(
              recipientsTable,
              recipientsTable.shareCount,
            );

            // Backfill v1 single-value contact rows into dedicated columns.
            await customStatement(
              "UPDATE recipients SET email = contact_value "
              "WHERE channel = 'email' AND email IS NULL",
            );
            await customStatement(
              "UPDATE recipients SET phone = contact_value "
              "WHERE channel != 'email' AND phone IS NULL",
            );

            await migrator.addColumn(
              shareHistoryTable,
              shareHistoryTable.documentTitleSnapshot,
            );
            await migrator.addColumn(
              shareHistoryTable,
              shareHistoryTable.documentVersion,
            );
            await migrator.addColumn(
              shareHistoryTable,
              shareHistoryTable.status,
            );
            await migrator.addColumn(
              shareHistoryTable,
              shareHistoryTable.confirmedAt,
            );
          }
          if (from < 3) {
            await migrator.addColumn(
              documentsTable,
              documentsTable.annotationsJson,
            );
          }
          if (from < 4) {
            await migrator.createTable(userProfileTable);
            await migrator.addColumn(
              documentsTable,
              documentsTable.formSessionJson,
            );
          }
          if (from < 5) {
            await migrator.addColumn(
              userProfileTable,
              userProfileTable.gender,
            );
            await migrator.addColumn(
              userProfileTable,
              userProfileTable.onboardingCompleted,
            );
            await migrator.addColumn(
              userProfileTable,
              userProfileTable.reminderDismissedAt,
            );
            // Existing users who already saved info before v5 skip onboarding.
            await customStatement(
              'UPDATE user_profile SET onboarding_completed = 1',
            );
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'ged_database');
  }
}
