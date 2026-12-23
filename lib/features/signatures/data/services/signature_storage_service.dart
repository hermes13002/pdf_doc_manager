import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import '../../../../core/errors/app_exception.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/id_generator.dart';
import '../../domain/models/saved_signature.dart';
import '../../domain/repositories/signature_repository.dart';

/// Saves drawn signatures and imports PNG/JPEG signature images into GED's
/// private `signatures` directory, trimming surrounding empty space while
/// preserving PNG transparency.
class SignatureStorageService {
  SignatureStorageService({
    required this._storageService,
    required this._signatureRepository,
    DateTime Function()? clock,
    String Function()? idGenerator,
  })  : _clock = clock ?? DateTime.now,
        _idGenerator = idGenerator ?? IdGenerator.next;

  final LocalStorageService _storageService;
  final SignatureRepository _signatureRepository;
  final DateTime Function() _clock;
  final String Function() _idGenerator;

  /// Saves a drawn PNG signature byte array and records it in Drift.
  Future<SavedSignature> saveDrawnSignature({
    required Uint8List pngBytes,
    String label = 'Drawn signature',
    bool setAsDefault = false,
  }) async {
    return _persistSignatureBytes(
      rawBytes: pngBytes,
      label: label,
      trimWhitespace: true,
      setAsDefault: setAsDefault,
    );
  }

  /// Opens the native image picker for PNG/JPEG signature images and imports
  /// a private trimmed copy into GED storage.
  Future<SavedSignature?> pickAndImportSignature({
    String label = 'Imported signature',
    bool setAsDefault = false,
  }) async {
    final file = await FilePicker.pickFile(
      dialogTitle: 'Select a signature image',
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg'],
    );
    if (file == null) {
      return null;
    }

    final bytes = await file.readAsBytes();
    final stem = p.basenameWithoutExtension(file.name).trim();
    return _persistSignatureBytes(
      rawBytes: bytes,
      label: stem.isNotEmpty ? stem : label,
      trimWhitespace: true,
      setAsDefault: setAsDefault,
    );
  }

  /// Persists raw image bytes directly (useful for unit tests and import flows).
  Future<SavedSignature> importSignatureBytes({
    required Uint8List rawBytes,
    required String label,
    bool trimWhitespace = true,
    bool setAsDefault = false,
  }) {
    return _persistSignatureBytes(
      rawBytes: rawBytes,
      label: label,
      trimWhitespace: trimWhitespace,
      setAsDefault: setAsDefault,
    );
  }

  /// Deletes the signature metadata and its private PNG file on disk.
  Future<void> deleteSignature(SavedSignature signature) async {
    await _signatureRepository.deleteById(signature.id);
    final file = File(signature.imagePath);
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (error) {
      AppLogger.warning(
        'Could not delete signature image file: $error',
        name: 'GED.Signature',
      );
    }
  }

  Future<SavedSignature> _persistSignatureBytes({
    required Uint8List rawBytes,
    required String label,
    required bool trimWhitespace,
    required bool setAsDefault,
  }) async {
    if (rawBytes.isEmpty) {
      throw const StorageException('Signature image is empty.');
    }

    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      throw const StorageException(
        'Please choose a valid PNG or JPEG signature image.',
      );
    }

    final processed = trimWhitespace ? _trimEmptyBorder(decoded) : decoded;
    final pngBytes = img.encodePng(processed);

    final dirs = await _storageService.initialize();
    final id = _idGenerator();
    final targetPath = p.join(dirs.signatures.path, '$id.png');
    final targetFile = File(targetPath);

    if (await targetFile.exists()) {
      throw const StorageException(
        'A signature file with the same internal name already exists.',
      );
    }

    await targetFile.writeAsBytes(pngBytes, flush: true);

    final now = _clock();
    final signature = SavedSignature(
      id: id,
      label: label.trim().isEmpty ? 'Signature' : label.trim(),
      imagePath: targetFile.path,
      isDefault: setAsDefault,
      createdAt: now,
      updatedAt: now,
    );

    await _signatureRepository.save(signature);
    AppLogger.info(
      'Saved signature: id=$id, size=${pngBytes.length}, path="$targetPath"',
      name: 'GED.Signature',
    );
    return signature;
  }

  /// Trims transparent (alpha < 12) or near-white border pixels while keeping
  /// a small readable margin around the signature strokes.
  img.Image _trimEmptyBorder(img.Image source) {
    final rgba = source.convert(numChannels: 4);
    var minX = rgba.width;
    var minY = rgba.height;
    var maxX = -1;
    var maxY = -1;

    for (var y = 0; y < rgba.height; y++) {
      for (var x = 0; x < rgba.width; x++) {
        final pixel = rgba.getPixel(x, y);
        final a = pixel.a.toInt();
        final r = pixel.r.toInt();
        final g = pixel.g.toInt();
        final b = pixel.b.toInt();
        final isTransparent = a < 12;
        final isNearWhite = a > 240 && r > 245 && g > 245 && b > 245;
        if (!isTransparent && !isNearWhite) {
          if (x < minX) minX = x;
          if (y < minY) minY = y;
          if (x > maxX) maxX = x;
          if (y > maxY) maxY = y;
        }
      }
    }

    if (maxX < minX || maxY < minY) {
      return rgba;
    }

    const pad = 12;
    final cropX = (minX - pad).clamp(0, rgba.width - 1);
    final cropY = (minY - pad).clamp(0, rgba.height - 1);
    final cropW = (maxX - minX + 1 + pad * 2).clamp(1, rgba.width - cropX);
    final cropH = (maxY - minY + 1 + pad * 2).clamp(1, rgba.height - cropY);

    return img.copyCrop(rgba, x: cropX, y: cropY, width: cropW, height: cropH);
  }
}

