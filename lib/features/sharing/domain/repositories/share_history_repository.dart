import '../models/share_record.dart';

/// Contract for recording and querying document sharing history.
abstract class ShareHistoryRepository {
  Stream<List<ShareRecord>> watchForDocument(String documentId);

  Stream<List<ShareRecord>> watchRecent({int limit = 30});

  Future<ShareRecord?> getById(String id);

  Future<void> record(ShareRecord entry);

  Future<void> updateStatus({
    required String id,
    required ShareStatus status,
    DateTime? confirmedAt,
  });
}
