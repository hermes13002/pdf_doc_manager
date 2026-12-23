import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/models/recipient.dart';
import '../../domain/repositories/recipient_repository.dart';

/// Drift-backed implementation of [RecipientRepository].
class DriftRecipientRepository implements RecipientRepository {
  DriftRecipientRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Recipient>> watchAll({
    String query = '',
    RecipientSortOrder sortOrder = RecipientSortOrder.name,
  }) {
    final trimmed = query.trim().toLowerCase();
    final statement = _db.select(_db.recipientsTable);

    switch (sortOrder) {
      case RecipientSortOrder.name:
        statement.orderBy([
          (t) => OrderingTerm.desc(t.isFavorite),
          (t) => OrderingTerm.asc(t.displayName.lower()),
        ]);
      case RecipientSortOrder.recentlyUsed:
        statement.orderBy([
          (t) => OrderingTerm.desc(
                coalesce([t.lastSharedAt, t.updatedAt]),
              ),
          (t) => OrderingTerm.asc(t.displayName.lower()),
        ]);
    }

    if (trimmed.isNotEmpty) {
      statement.where(
        (t) =>
            t.displayName.lower().like('%$trimmed%') |
            t.contactValue.lower().like('%$trimmed%') |
            t.email.lower().like('%$trimmed%') |
            t.phone.lower().like('%$trimmed%'),
      );
    }

    return statement.watch().map((rows) => rows.map(_mapRow).toList());
  }

  @override
  Stream<List<Recipient>> watchRecent({int limit = 5}) {
    final statement = _db.select(_db.recipientsTable)
      ..orderBy([
        (t) => OrderingTerm.desc(
              coalesce([t.lastSharedAt, t.updatedAt]),
            ),
      ])
      ..limit(limit);

    return statement.watch().map((rows) => rows.map(_mapRow).toList());
  }

  @override
  Future<Recipient?> getById(String id) async {
    final row = await (_db.select(_db.recipientsTable)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _mapRow(row);
  }

  @override
  Future<void> save(Recipient recipient) async {
    final cleanEmail = _nullIfBlank(recipient.email);
    final cleanPhone = _nullIfBlank(recipient.phone);
    final primaryContact = recipient.primaryDetail.trim().isNotEmpty
        ? recipient.primaryDetail.trim()
        : (cleanEmail ?? cleanPhone ?? '-');

    await _db.into(_db.recipientsTable).insertOnConflictUpdate(
          RecipientsTableCompanion(
            id: Value(recipient.id),
            displayName: Value(recipient.displayName.trim()),
            channel: Value(recipient.channel.storageKey),
            contactValue: Value(primaryContact),
            email: Value(cleanEmail),
            phone: Value(cleanPhone),
            preferredEmailApp: Value(recipient.preferredEmailApp.storageKey),
            notes: Value(_nullIfBlank(recipient.notes)),
            isFavorite: Value(recipient.isFavorite),
            shareCount: Value(recipient.shareCount),
            createdAt: Value(recipient.createdAt),
            updatedAt: Value(recipient.updatedAt),
            lastSharedAt: Value(recipient.lastSharedAt),
          ),
        );
  }

  @override
  Future<void> recordConfirmedShare(
    String recipientId,
    DateTime sharedAt,
  ) async {
    await _db.transaction(() async {
      final existing = await getById(recipientId);
      if (existing == null) {
        return;
      }
      await (_db.update(_db.recipientsTable)
            ..where((t) => t.id.equals(recipientId)))
          .write(
        RecipientsTableCompanion(
          shareCount: Value(existing.shareCount + 1),
          lastSharedAt: Value(sharedAt),
          updatedAt: Value(sharedAt),
        ),
      );
    });
  }

  @override
  Future<void> deleteById(String id) async {
    await (_db.delete(_db.recipientsTable)..where((t) => t.id.equals(id))).go();
  }

  String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  Recipient _mapRow(RecipientRow row) {
    final channel = RecipientChannel.fromKey(row.channel);
    final email = row.email ??
        (channel == RecipientChannel.email ? row.contactValue : null);
    final phone = row.phone ??
        (channel != RecipientChannel.email ? row.contactValue : null);

    return Recipient(
      id: row.id,
      displayName: row.displayName,
      channel: channel,
      contactValue: row.contactValue,
      email: email,
      phone: phone,
      preferredEmailApp: PreferredEmailApp.fromKey(row.preferredEmailApp),
      notes: row.notes,
      isFavorite: row.isFavorite,
      shareCount: row.shareCount,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      lastSharedAt: row.lastSharedAt,
    );
  }
}
