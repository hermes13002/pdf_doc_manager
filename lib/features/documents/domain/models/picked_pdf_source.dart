import 'dart:typed_data';

/// Abstraction over a picked PDF file so import logic stays decoupled
/// from platform-specific picker plugins and easy to unit test.
abstract class PickedPdfSource {
  /// Original display filename (e.g. `Lease Agreement.pdf`).
  String get name;

  /// Optional file extension without a leading dot (e.g. `pdf`).
  String? get extension;

  /// Reported file size in bytes when available from the OS picker.
  int? get sizeBytes;

  /// Opens a byte stream to copy the file without loading it all into RAM.
  Stream<Uint8List> openReadStream();
}

