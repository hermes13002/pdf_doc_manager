import 'package:drift/drift.dart';

import 'documents_table.dart';
import 'recipients_table.dart';

/// Records document sharing events with foreign keys to documents and recipients.
@DataClassName('ShareHistoryRow')
class ShareHistoryTable extends Table {
  @override
  String get tableName => 'share_history';

  TextColumn get id => text()();

  TextColumn get documentId => text().references(
        DocumentsTable,
        #id,
        onDelete: KeyAction.cascade,
      )();

  TextColumn get recipientId => text().nullable().references(
        RecipientsTable,
        #id,
        onDelete: KeyAction.setNull,
      )();

  /// Channel key: 'email', 'whatsapp', or 'other'.
  TextColumn get channel => text()();

  /// Human-readable recipient snapshot preserved if a saved recipient is deleted.
  TextColumn get recipientSnapshot => text()();

  /// Document title snapshot for fast, readable history display.
  TextColumn get documentTitleSnapshot =>
      text().withDefault(const Constant(''))();

  /// Version key: 'original' or 'edited'.
  TextColumn get documentVersion =>
      text().withDefault(const Constant('original'))();

  /// Status key: 'prepared', 'user_confirmed', or 'cancelled'.
  TextColumn get status => text().withDefault(const Constant('prepared'))();

  TextColumn get sharedFilePath => text()();

  DateTimeColumn get sharedAt => dateTime()();

  DateTimeColumn get confirmedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
