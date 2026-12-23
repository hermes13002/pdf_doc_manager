import '../models/picked_pdf_source.dart';

/// Contract for selecting a PDF document from the device.
abstract class PdfPicker {
  /// Opens the native picker and returns the selected file, or `null` if cancelled.
  Future<PickedPdfSource?> pickPdf();
}

