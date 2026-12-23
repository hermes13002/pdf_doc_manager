import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../../domain/models/picked_pdf_source.dart';
import '../../domain/services/pdf_picker.dart';

/// [PdfPicker] backed by `file_picker` using Android's native document picker.
///
/// Supports Android `content://` URIs via [PlatformFile.readAsByteStream]
/// without requesting broad external storage permissions.
class FilePickerPdfPicker implements PdfPicker {
  const FilePickerPdfPicker();

  @override
  Future<PickedPdfSource?> pickPdf() async {
    final file = await FilePicker.pickFile(
      dialogTitle: 'Select a PDF document',
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (file == null) {
      return null;
    }
    return _PlatformPickedPdfSource(file);
  }
}

class _PlatformPickedPdfSource implements PickedPdfSource {
  _PlatformPickedPdfSource(this._file);

  final PlatformFile _file;

  @override
  String get name => _file.name;

  @override
  String? get extension => _file.extension;

  @override
  int? get sizeBytes => _file.lengthSync();

  @override
  Stream<Uint8List> openReadStream() => _file.readAsByteStream();
}

