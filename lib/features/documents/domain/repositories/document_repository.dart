import '../models/document_item.dart';

/// Contract for persisting and querying PDF document metadata.
abstract class DocumentRepository {
  Stream<List<DocumentItem>> watchAll({String query = ''});

  Stream<List<DocumentItem>> watchRecent({int limit = 5});

  Future<DocumentItem?> getById(String id);

  Future<void> save(DocumentItem document);

  Future<void> markOpened(String id, {int? pageCount});

  /// Persists the in-progress editor draft without modifying exported PDFs or status.
  Future<void> saveDraftAnnotations(String id, String annotationsJson);

  /// Persists the smart-form detection/filling session state for later resumption.
  Future<void> saveFormSession(String id, String formSessionJson);

  Future<void> deleteById(String id);
}

