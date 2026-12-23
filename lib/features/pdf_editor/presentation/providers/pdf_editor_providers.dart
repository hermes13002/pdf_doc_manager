import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../documents/presentation/providers/document_providers.dart';
import '../../data/services/pdf_export_service.dart';

final pdfExportServiceProvider = Provider<PdfExportService>((ref) {
  return PdfExportService(
    storageService: ref.watch(localStorageServiceProvider),
    documentRepository: ref.watch(documentRepositoryProvider),
  );
});

