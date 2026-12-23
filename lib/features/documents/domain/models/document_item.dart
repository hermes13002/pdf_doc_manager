/// Lifecycle status of a PDF managed by GED.
enum DocumentStatus {
  original('original', 'Original'),
  edited('edited', 'Edited'),
  exported('exported', 'Exported');

  const DocumentStatus(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static DocumentStatus fromKey(String key) {
    return DocumentStatus.values.firstWhere(
      (status) => status.storageKey == key,
      orElse: () => DocumentStatus.original,
    );
  }
}

/// Domain model representing a PDF document entry.
class DocumentItem {
  const DocumentItem({
    required this.id,
    required this.title,
    required this.originalFilePath,
    this.editedFilePath,
    this.exportedFilePath,
    this.thumbnailPath,
    this.pageCount = 0,
    this.fileSizeBytes = 0,
    this.status = DocumentStatus.original,
    required this.createdAt,
    required this.updatedAt,
    this.lastOpenedAt,
    this.annotationsJson,
  });

  final String id;
  final String title;
  final String originalFilePath;
  final String? editedFilePath;
  final String? exportedFilePath;
  final String? thumbnailPath;
  final int pageCount;
  final int fileSizeBytes;
  final DocumentStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastOpenedAt;

  /// Serialized JSON of editable elements so users can reopen and continue editing.
  final String? annotationsJson;

  DocumentItem copyWith({
    String? id,
    String? title,
    String? originalFilePath,
    String? editedFilePath,
    String? exportedFilePath,
    String? thumbnailPath,
    int? pageCount,
    int? fileSizeBytes,
    DocumentStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastOpenedAt,
    String? annotationsJson,
  }) {
    return DocumentItem(
      id: id ?? this.id,
      title: title ?? this.title,
      originalFilePath: originalFilePath ?? this.originalFilePath,
      editedFilePath: editedFilePath ?? this.editedFilePath,
      exportedFilePath: exportedFilePath ?? this.exportedFilePath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      pageCount: pageCount ?? this.pageCount,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
      annotationsJson: annotationsJson ?? this.annotationsJson,
    );
  }
}
