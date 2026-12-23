import 'package:drift/drift.dart';

/// Stores frequently used sharing recipients (email, WhatsApp, or other).
@DataClassName('RecipientRow')
class RecipientsTable extends Table {
  @override
  String get tableName => 'recipients';

  TextColumn get id => text()();

  TextColumn get displayName => text().withLength(min: 1, max: 160)();

  /// Preferred channel key: 'email', 'whatsapp', or 'other'.
  TextColumn get channel => text()();

  /// Primary contact summary kept for backward compatibility with v1 rows.
  TextColumn get contactValue => text().withLength(min: 1, max: 255)();

  /// Optional email address (at least one of [email] or [phone] is required).
  TextColumn get email => text().nullable()();

  /// Optional phone number (at least one of [email] or [phone] is required).
  TextColumn get phone => text().nullable()();

  /// Optional preferred email app key ('any', 'gmail', 'outlook').
  TextColumn get preferredEmailApp => text().nullable()();

  TextColumn get notes => text().nullable()();

  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  /// Incremented only when the user explicitly confirms completing a share.
  IntColumn get shareCount => integer().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  DateTimeColumn get lastSharedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
