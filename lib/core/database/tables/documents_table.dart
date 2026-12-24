import 'package:drift/drift.dart';

/// Stores PDF document metadata and local disk paths (never raw PDF bytes).
@DataClassName('DocumentRow')
class DocumentsTable extends Table {
  @override
  String get tableName => 'documents';

  TextColumn get id => text()();

  TextColumn get title => text().withLength(min: 1, max: 255)();

  TextColumn get originalFilePath => text()();

  TextColumn get editedFilePath => text().nullable()();

  TextColumn get exportedFilePath => text().nullable()();

  TextColumn get thumbnailPath => text().nullable()();

  IntColumn get pageCount => integer().withDefault(const Constant(0))();

  IntColumn get fileSizeBytes => integer().withDefault(const Constant(0))();

  /// Status key: 'original', 'edited', or 'exported'.
  TextColumn get status => text().withDefault(const Constant('original'))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  DateTimeColumn get lastOpenedAt => dateTime().nullable()();

  /// Serialized JSON list of editable [EditorElement] overlays for re-editing.
  TextColumn get annotationsJson => text().nullable()();

  /// Serialized JSON snapshot of detected smart-form fields and skip states.
  TextColumn get formSessionJson => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

