import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/models/share_record.dart';
import '../../domain/repositories/share_history_repository.dart';

/// Drift-backed implementation of [ShareHistoryRepository].
class DriftShareHistoryRepository implements ShareHistoryRepository {
  DriftShareHistoryRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<ShareRecord>> watchForDocument(String documentId) {
    final statement = _db.select(_db.shareHistoryTable)
      ..where((t) => t.documentId.equals(documentId))
      ..orderBy([(t) => OrderingTerm.desc(t.sharedAt)]);

    return statement.watch().map((rows) => rows.map(_mapRow).toList());
  }

  @override
  Stream<List<ShareRecord>> watchRecent({int limit = 30}) {
    final statement = _db.select(_db.shareHistoryTable)
      ..orderBy([(t) => OrderingTerm.desc(t.sharedAt)])
      ..limit(limit);

    return statement.watch().map((rows) => rows.map(_mapRow).toList());
  }

  @override
  Future<ShareRecord?> getById(String id) async {
    final row = await (_db.select(_db.shareHistoryTable)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _mapRow(row);
  }

  @override
  Future<void> record(ShareRecord entry) async {
    await _db.into(_db.shareHistoryTable).insertOnConflictUpdate(
          ShareHistoryTableCompanion(
            id: Value(entry.id),
            documentId: Value(entry.documentId),
            recipientId: Value(entry.recipientId),
            channel: Value(entry.channel.storageKey),
            recipientSnapshot: Value(entry.recipientSnapshot),
            documentTitleSnapshot: Value(entry.documentTitleSnapshot),
            documentVersion: Value(entry.documentVersion.storageKey),
            status: Value(entry.status.storageKey),
            sharedFilePath: Value(entry.sharedFilePath),
            sharedAt: Value(entry.sharedAt),
            confirmedAt: Value(entry.confirmedAt),
          ),
        );
  }

  @override
  Future<void> updateStatus({
    required String id,
    required ShareStatus status,
    DateTime? confirmedAt,
  }) async {
    await (_db.update(_db.shareHistoryTable)..where((t) => t.id.equals(id)))
        .write(
      ShareHistoryTableCompanion(
        status: Value(status.storageKey),
        confirmedAt: confirmedAt != null
            ? Value(confirmedAt)
            : const Value.absent(),
      ),
    );
  }

  ShareRecord _mapRow(ShareHistoryRow row) {
    return ShareRecord(
      id: row.id,
      documentId: row.documentId,
      recipientId: row.recipientId,
      channel: ShareChannel.fromKey(row.channel),
      recipientSnapshot: row.recipientSnapshot,
      documentTitleSnapshot: row.documentTitleSnapshot,
      documentVersion: SharedDocumentVersion.fromKey(row.documentVersion),
      status: ShareStatus.fromKey(row.status),
      sharedFilePath: row.sharedFilePath,
      sharedAt: row.sharedAt,
      confirmedAt: row.confirmedAt,
    );
  }
}
