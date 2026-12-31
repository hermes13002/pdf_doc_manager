import 'package:drift/drift.dart';

/// Stores the user's reusable local personal information profile for autofill.
///
/// Intentionally limited to low-sensitivity contact/identity fields because the
/// SQLite database lives unencrypted inside the app's private sandbox.
@DataClassName('UserProfileRow')
class UserProfileTable extends Table {
  @override
  String get tableName => 'user_profile';

  /// Singleton row key (always `'default'`).
  TextColumn get id => text()();

  TextColumn get firstName => text().nullable()();

  TextColumn get middleName => text().nullable()();

  TextColumn get lastName => text().nullable()();

  TextColumn get fullName => text().nullable()();

  TextColumn get email => text().nullable()();

  TextColumn get phone => text().nullable()();

  TextColumn get streetAddress => text().nullable()();

  TextColumn get city => text().nullable()();

  TextColumn get stateRegion => text().nullable()();

  TextColumn get postalCode => text().nullable()();

  TextColumn get country => text().nullable()();

  TextColumn get dateOfBirth => text().nullable()();

  TextColumn get gender => text().nullable()();

  /// JSON array of user-defined custom fields: `[{"id","label","value"}, ...]`.
  TextColumn get customFieldsJson => text().nullable()();

  BoolColumn get autofillEnabled =>
      boolean().withDefault(const Constant(true))();

  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get reminderDismissedAt => dateTime().nullable()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
