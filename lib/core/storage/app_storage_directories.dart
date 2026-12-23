import 'dart:io';

/// Resolved local directories used by GED for storing files outside SQLite.
class AppStorageDirectories {
  const AppStorageDirectories({
    required this.root,
    required this.originalPdfs,
    required this.editedPdfs,
    required this.exportedPdfs,
    required this.signatures,
    required this.thumbnails,
    required this.temp,
  });

  final Directory root;
  final Directory originalPdfs;
  final Directory editedPdfs;
  final Directory exportedPdfs;
  final Directory signatures;
  final Directory thumbnails;
  final Directory temp;

  List<Directory> get all => [
        root,
        originalPdfs,
        editedPdfs,
        exportedPdfs,
        signatures,
        thumbnails,
        temp,
      ];
}

