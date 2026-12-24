import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/models/document_item.dart';
import '../../domain/repositories/document_repository.dart';

/// Drift-backed implementation of [DocumentRepository].
class DriftDocumentRepository implements DocumentRepository {
  DriftDocumentRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<DocumentItem>> watchAll({String query = ''}) {
    final trimmed = query.trim().toLowerCase();
    final statement = _db.select(_db.documentsTable)
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);

    if (trimmed.isNotEmpty) {
      statement.where((t) => t.title.lower().like('%$trimmed%'));
    }

    return statement.watch().map((rows) => rows.map(_mapRow).toList());
  }

  @override
  Stream<List<DocumentItem>> watchRecent({int limit = 5}) {
    final statement = _db.select(_db.documentsTable)
      ..orderBy([
        (t) => OrderingTerm.desc(
              coalesce([t.lastOpenedAt, t.updatedAt]),
            ),
      ])
      ..limit(limit);

    return statement.watch().map((rows) => rows.map(_mapRow).toList());
  }

  @override
  Future<DocumentItem?> getById(String id) async {
    final row = await (_db.select(_db.documentsTable)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _mapRow(row);
  }

  @override
  Future<void> save(DocumentItem document) async {
    await _db.into(_db.documentsTable).insertOnConflictUpdate(
          DocumentsTableCompanion(
            id: Value(document.id),
            title: Value(document.title),
            originalFilePath: Value(document.originalFilePath),
            editedFilePath: Value(document.editedFilePath),
            exportedFilePath: Value(document.exportedFilePath),
            thumbnailPath: Value(document.thumbnailPath),
            pageCount: Value(document.pageCount),
            fileSizeBytes: Value(document.fileSizeBytes),
            status: Value(document.status.storageKey),
            createdAt: Value(document.createdAt),
            updatedAt: Value(document.updatedAt),
            lastOpenedAt: Value(document.lastOpenedAt),
            annotationsJson: Value(document.annotationsJson),
            formSessionJson: Value(document.formSessionJson),
          ),
        );
  }

  @override
  Future<void> markOpened(String id, {int? pageCount}) async {
    final now = DateTime.now();
    await (_db.update(_db.documentsTable)..where((t) => t.id.equals(id))).write(
      DocumentsTableCompanion(
        lastOpenedAt: Value(now),
        updatedAt: Value(now),
        pageCount: pageCount != null && pageCount > 0
            ? Value(pageCount)
            : const Value.absent(),
      ),
    );
  }

  @override
  Future<void> saveDraftAnnotations(String id, String annotationsJson) async {
    await (_db.update(_db.documentsTable)..where((t) => t.id.equals(id))).write(
      DocumentsTableCompanion(
        annotationsJson: Value(annotationsJson),
      ),
    );
  }

  @override
  Future<void> saveFormSession(String id, String formSessionJson) async {
    await (_db.update(_db.documentsTable)..where((t) => t.id.equals(id))).write(
      DocumentsTableCompanion(
        formSessionJson: Value(formSessionJson),
      ),
    );
  }

  @override
  Future<void> deleteById(String id) async {
    await (_db.delete(_db.documentsTable)..where((t) => t.id.equals(id))).go();
  }

  DocumentItem _mapRow(DocumentRow row) {
    return DocumentItem(
      id: row.id,
      title: row.title,
      originalFilePath: row.originalFilePath,
      editedFilePath: row.editedFilePath,
      exportedFilePath: row.exportedFilePath,
      thumbnailPath: row.thumbnailPath,
      pageCount: row.pageCount,
      fileSizeBytes: row.fileSizeBytes,
      status: DocumentStatus.fromKey(row.status),
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      lastOpenedAt: row.lastOpenedAt,
      annotationsJson: row.annotationsJson,
      formSessionJson: row.formSessionJson,
    );
  }
}

