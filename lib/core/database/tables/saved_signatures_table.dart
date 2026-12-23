import 'package:drift/drift.dart';

/// Stores saved signature metadata and local image path (never raw image bytes).
@DataClassName('SavedSignatureRow')
class SavedSignaturesTable extends Table {
  @override
  String get tableName => 'saved_signatures';

  TextColumn get id => text()();

  TextColumn get label => text().withLength(min: 1, max: 120)();

  TextColumn get imagePath => text()();

  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

