import '../models/recipient.dart';

/// Contract for persisting and querying saved sharing recipients.
abstract class RecipientRepository {
  Stream<List<Recipient>> watchAll({
    String query = '',
    RecipientSortOrder sortOrder = RecipientSortOrder.name,
  });

  Stream<List<Recipient>> watchRecent({int limit = 5});

  Future<Recipient?> getById(String id);

  Future<void> save(Recipient recipient);

  /// Increments `shareCount` and updates `lastSharedAt` ONLY when the user
  /// explicitly confirms completing a share action.
  Future<void> recordConfirmedShare(String recipientId, DateTime sharedAt);

  Future<void> deleteById(String id);
}
