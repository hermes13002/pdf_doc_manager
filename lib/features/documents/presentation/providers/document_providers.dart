import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/drift_document_repository.dart';
import '../../data/services/file_picker_pdf_picker.dart';
import '../../data/services/pdf_import_service.dart';
import '../../domain/models/document_item.dart';
import '../../domain/repositories/document_repository.dart';
import '../../domain/services/pdf_picker.dart';

final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  return DriftDocumentRepository(ref.watch(appDatabaseProvider));
});

final pdfPickerProvider = Provider<PdfPicker>((ref) {
  return const FilePickerPdfPicker();
});

final pdfImportServiceProvider = Provider<PdfImportService>((ref) {
  return PdfImportService(
    storageService: ref.watch(localStorageServiceProvider),
    documentRepository: ref.watch(documentRepositoryProvider),
  );
});

class PdfImportController extends AsyncNotifier<DocumentItem?> {
  @override
  DocumentItem? build() => null;

  /// Launches the native document picker and imports the chosen PDF.
  /// Returns the imported [DocumentItem], or `null` if the user cancelled.
  Future<DocumentItem?> pickAndImport() async {
    state = const AsyncLoading();
    try {
      final source = await ref.read(pdfPickerProvider).pickPdf();
      if (source == null) {
        state = const AsyncData(null);
        return null;
      }

      final imported =
          await ref.read(pdfImportServiceProvider).importPickedPdf(source);
      ref.invalidate(storageUsageBytesProvider);
      state = AsyncData(imported);
      return imported;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }
}

final pdfImportControllerProvider =
    AsyncNotifierProvider<PdfImportController, DocumentItem?>(
  PdfImportController.new,
);

class DocumentSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String value) => state = value;

  void clear() => state = '';
}

final documentSearchQueryProvider =
    NotifierProvider<DocumentSearchQueryNotifier, String>(
  DocumentSearchQueryNotifier.new,
);

final documentsListProvider = StreamProvider<List<DocumentItem>>((ref) {
  final query = ref.watch(documentSearchQueryProvider);
  return ref.watch(documentRepositoryProvider).watchAll(query: query);
});

final recentDocumentsProvider = StreamProvider<List<DocumentItem>>((ref) {
  return ref.watch(documentRepositoryProvider).watchRecent(limit: 5);
});
