import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../documents/domain/models/document_item.dart';
import '../../../documents/presentation/providers/document_providers.dart';

/// Loads a document record by ID from Drift for the PDF viewer.
final viewerDocumentProvider =
    FutureProvider.autoDispose.family<DocumentItem?, String>((ref, id) {
  return ref.watch(documentRepositoryProvider).getById(id);
});

/// Verifies that the document's PDF file exists on disk before rendering.
final viewerFileExistsProvider =
    FutureProvider.autoDispose.family<bool, String>((ref, path) {
  return ref.watch(pdfImportServiceProvider).fileExists(path);
});

