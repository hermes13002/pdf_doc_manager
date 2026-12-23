import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../../core/errors/app_exception.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/id_generator.dart';
import '../../domain/models/document_item.dart';
import '../../domain/models/picked_pdf_source.dart';
import '../../domain/repositories/document_repository.dart';

/// Validates and copies imported PDFs into GED's private storage directory,
/// then records their metadata in Drift.
class PdfImportService {
  PdfImportService({
    required this._storageService,
    required this._documentRepository,
    DateTime Function()? clock,
    String Function()? idGenerator,
  })  : _clock = clock ?? DateTime.now,
        _idGenerator = idGenerator ?? IdGenerator.next;

  static const List<int> _pdfMagicHeader = [0x25, 0x50, 0x44, 0x46, 0x2D]; // %PDF-

  final LocalStorageService _storageService;
  final DocumentRepository _documentRepository;
  final DateTime Function() _clock;
  final String Function() _idGenerator;

  /// Validates [source], streams it into private app storage under a unique
  /// internal filename, persists metadata, and returns the saved [DocumentItem].
  Future<DocumentItem> importPickedPdf(PickedPdfSource source) async {
    AppLogger.info(
      'Starting PDF import: name="${source.name}", ext="${source.extension}", reportedSize=${source.sizeBytes}',
      name: 'GED.Import',
    );
    _validateMetadata(source);

    final dirs = await _storageService.initialize();
    final documentId = _idGenerator();
    final uniqueFileName = '$documentId.pdf';
    final tempPath = p.join(dirs.temp.path, 'import_$uniqueFileName.tmp');
    final targetPath = p.join(dirs.originalPdfs.path, uniqueFileName);

    final tempFile = File(tempPath);
    final headerBuffer = <int>[];
    var totalBytes = 0;

    IOSink? sink;
    try {
      sink = tempFile.openWrite();

      await for (final chunk in source.openReadStream()) {
        if (chunk.isEmpty) {
          continue;
        }
        if (headerBuffer.length < _pdfMagicHeader.length) {
          final needed = _pdfMagicHeader.length - headerBuffer.length;
          headerBuffer.addAll(chunk.take(needed));
        }
        sink.add(chunk);
        totalBytes += chunk.length;
      }

      await sink.flush();
      await sink.close();
      sink = null;

      if (totalBytes == 0) {
        throw const StorageException('The selected file is empty.');
      }

      if (!_hasValidPdfHeader(headerBuffer)) {
        throw const StorageException(
          'The selected file is not a valid PDF document.',
        );
      }

      final targetFile = await _moveSafely(tempFile, targetPath);

      final now = _clock();
      final document = DocumentItem(
        id: documentId,
        title: _displayTitleFromFilename(source.name),
        originalFilePath: targetFile.path,
        fileSizeBytes: totalBytes,
        status: DocumentStatus.original,
        createdAt: now,
        updatedAt: now,
        lastOpenedAt: now,
      );

      await _documentRepository.save(document);
      AppLogger.info(
        'PDF imported: id=${document.id}, title="${document.title}", bytes=${document.fileSizeBytes}, path="${document.originalFilePath}"',
        name: 'GED.Import',
      );
      return document;
    } on AppException catch (error, stackTrace) {
      AppLogger.warning(
        'PDF import rejected: ${error.message}',
        name: 'GED.Import',
      );
      AppLogger.error(
        'PDF import AppException',
        error: error,
        stackTrace: stackTrace,
        name: 'GED.Import',
      );
      await _safeClose(sink);
      await _safeDelete(tempFile);
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(
        'PDF import failed unexpectedly',
        error: error,
        stackTrace: stackTrace,
        name: 'GED.Import',
      );
      await _safeClose(sink);
      await _safeDelete(tempFile);
      throw StorageException(
        'Could not import the selected PDF file.',
        cause: error,
      );
    }
  }

  /// Checks whether the file at [filePath] currently exists on disk.
  Future<bool> fileExists(String filePath) {
    return File(filePath).exists();
  }

  void _validateMetadata(PickedPdfSource source) {
    final trimmedName = source.name.trim();
    if (trimmedName.isEmpty) {
      throw const StorageException('The selected file has no valid name.');
    }

    final ext = (source.extension ?? p.extension(trimmedName).replaceFirst('.', ''))
        .toLowerCase();
    if (ext != 'pdf') {
      throw const StorageException('Please select a PDF file (.pdf).');
    }

    final size = source.sizeBytes;
    if (size != null && size == 0) {
      throw const StorageException('The selected PDF file is empty.');
    }
  }

  bool _hasValidPdfHeader(List<int> bytes) {
    if (bytes.length < _pdfMagicHeader.length) {
      return false;
    }
    for (var i = 0; i < _pdfMagicHeader.length; i++) {
      if (bytes[i] != _pdfMagicHeader[i]) {
        return false;
      }
    }
    return true;
  }

  String _displayTitleFromFilename(String filename) {
    final base = p.basename(filename.trim());
    final ext = p.extension(base);
    if (ext.toLowerCase() == '.pdf' && base.length > ext.length) {
      return base.substring(0, base.length - ext.length).trim();
    }
    return base;
  }

  Future<File> _moveSafely(File source, String targetPath) async {
    final target = File(targetPath);
    if (await target.exists()) {
      throw const StorageException(
        'A file with the same internal name already exists.',
      );
    }

    try {
      return await source.rename(targetPath);
    } on FileSystemException {
      // Fallback for cross-filesystem moves (e.g. Android cache -> app files).
      final copied = await source.copy(targetPath);
      await _safeDelete(source);
      return copied;
    }
  }

  Future<void> _safeClose(IOSink? sink) async {
    if (sink == null) {
      return;
    }
    try {
      await sink.close();
    } catch (_) {}
  }

  Future<void> _safeDelete(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }
}
