import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/models/saved_signature.dart';
import '../../domain/repositories/signature_repository.dart';

/// Drift-backed implementation of [SignatureRepository].
class DriftSignatureRepository implements SignatureRepository {
  DriftSignatureRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<SavedSignature>> watchAll() {
    final statement = _db.select(_db.savedSignaturesTable)
      ..orderBy([
        (t) => OrderingTerm.desc(t.isDefault),
        (t) => OrderingTerm.desc(t.updatedAt),
      ]);

    return statement.watch().map((rows) => rows.map(_mapRow).toList());
  }

  @override
  Future<void> save(SavedSignature signature) async {
    await _db.into(_db.savedSignaturesTable).insertOnConflictUpdate(
          SavedSignaturesTableCompanion(
            id: Value(signature.id),
            label: Value(signature.label),
            imagePath: Value(signature.imagePath),
            isDefault: Value(signature.isDefault),
            createdAt: Value(signature.createdAt),
            updatedAt: Value(signature.updatedAt),
          ),
        );
  }

  @override
  Future<void> deleteById(String id) async {
    await (_db.delete(_db.savedSignaturesTable)
          ..where((t) => t.id.equals(id)))
        .go();
  }

  SavedSignature _mapRow(SavedSignatureRow row) {
    return SavedSignature(
      id: row.id,
      label: row.label,
      imagePath: row.imagePath,
      isDefault: row.isDefault,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}

