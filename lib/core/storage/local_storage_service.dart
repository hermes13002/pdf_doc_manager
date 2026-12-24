import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../errors/app_exception.dart';
import 'app_storage_directories.dart';

/// Manages GED's local filesystem directories using Path Provider.
///
/// PDF binaries and signature images are stored on disk in these directories;
/// SQLite stores only metadata and relative/absolute file paths.
class LocalStorageService {
  LocalStorageService({
    Future<Directory> Function()? documentsDirProvider,
    Future<Directory> Function()? tempDirProvider,
  })  : _documentsDirProvider =
            documentsDirProvider ?? getApplicationDocumentsDirectory,
        _tempDirProvider = tempDirProvider ?? getTemporaryDirectory;

  final Future<Directory> Function() _documentsDirProvider;
  final Future<Directory> Function() _tempDirProvider;

  AppStorageDirectories? _directories;

  /// Initializes and returns all GED storage directories, creating them if needed.
  Future<AppStorageDirectories> initialize() async {
    if (_directories != null) {
      return _directories!;
    }

    try {
      final appDocs = await _documentsDirProvider();
      final appTemp = await _tempDirProvider();

      final root = Directory(p.join(appDocs.path, 'ged'));
      final dirs = AppStorageDirectories(
        root: root,
        originalPdfs: Directory(p.join(root.path, 'pdfs', 'originals')),
        editedPdfs: Directory(p.join(root.path, 'pdfs', 'edited')),
        exportedPdfs: Directory(p.join(root.path, 'pdfs', 'exported')),
        signatures: Directory(p.join(root.path, 'signatures')),
        thumbnails: Directory(p.join(root.path, 'thumbnails')),
        temp: Directory(p.join(appTemp.path, 'ged_temp')),
      );

      for (final dir in dirs.all) {
        if (!await dir.exists()) {
          await dir.create(recursive: true);
        }
      }

      _directories = dirs;
      return dirs;
    } catch (error) {
      throw StorageException(
        'Failed to initialize local storage directories.',
        cause: error,
      );
    }
  }

  /// Calculates total bytes used across GED's managed directories.
  Future<int> calculateTotalSizeBytes() async {
    final dirs = await initialize();
    var total = 0;

    for (final dir in [
      dirs.originalPdfs,
      dirs.editedPdfs,
      dirs.exportedPdfs,
      dirs.signatures,
      dirs.thumbnails,
      dirs.temp,
    ]) {
      total += await _directorySizeBytes(dir);
    }

    return total;
  }

  /// Removes temporary files older than [maxAge] so orphaned import/export/share
  /// temp files do not accumulate while recent shared files remain readable.
  Future<int> cleanupStaleTempFiles({
    Duration maxAge = const Duration(hours: 24),
  }) async {
    final dirs = await initialize();
    if (!await dirs.temp.exists()) {
      return 0;
    }
    final cutoff = DateTime.now().subtract(maxAge);
    var deletedCount = 0;

    try {
      await for (final entity in dirs.temp.list(recursive: true)) {
        if (entity is File) {
          final stat = await entity.stat();
          if (stat.modified.isBefore(cutoff)) {
            await entity.delete();
            deletedCount++;
          }
        }
      }
    } catch (_) {
      // Best-effort cleanup; never block app startup.
    }
    return deletedCount;
  }

  /// Removes temporary files created by VeloLeaf.
  Future<void> clearTempFiles() async {
    final dirs = await initialize();
    if (!await dirs.temp.exists()) {
      return;
    }
    try {
      await for (final entity in dirs.temp.list()) {
        await entity.delete(recursive: true);
      }
    } catch (error) {
      throw StorageException(
        'Failed to clear temporary files.',
        cause: error,
      );
    }
  }

  Future<int> _directorySizeBytes(Directory directory) async {
    if (!await directory.exists()) {
      return 0;
    }
    var bytes = 0;
    await for (final entity in directory.list(recursive: true)) {
      if (entity is File) {
        bytes += await entity.length();
      }
    }
    return bytes;
  }
}

