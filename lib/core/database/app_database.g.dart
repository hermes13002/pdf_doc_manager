// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $DocumentsTableTable extends DocumentsTable
    with TableInfo<$DocumentsTableTable, DocumentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 255,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalFilePathMeta = const VerificationMeta(
    'originalFilePath',
  );
  @override
  late final GeneratedColumn<String> originalFilePath = GeneratedColumn<String>(
    'original_file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _editedFilePathMeta = const VerificationMeta(
    'editedFilePath',
  );
  @override
  late final GeneratedColumn<String> editedFilePath = GeneratedColumn<String>(
    'edited_file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exportedFilePathMeta = const VerificationMeta(
    'exportedFilePath',
  );
  @override
  late final GeneratedColumn<String> exportedFilePath = GeneratedColumn<String>(
    'exported_file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbnailPathMeta = const VerificationMeta(
    'thumbnailPath',
  );
  @override
  late final GeneratedColumn<String> thumbnailPath = GeneratedColumn<String>(
    'thumbnail_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pageCountMeta = const VerificationMeta(
    'pageCount',
  );
  @override
  late final GeneratedColumn<int> pageCount = GeneratedColumn<int>(
    'page_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fileSizeBytesMeta = const VerificationMeta(
    'fileSizeBytes',
  );
  @override
  late final GeneratedColumn<int> fileSizeBytes = GeneratedColumn<int>(
    'file_size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('original'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastOpenedAtMeta = const VerificationMeta(
    'lastOpenedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastOpenedAt = GeneratedColumn<DateTime>(
    'last_opened_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _annotationsJsonMeta = const VerificationMeta(
    'annotationsJson',
  );
  @override
  late final GeneratedColumn<String> annotationsJson = GeneratedColumn<String>(
    'annotations_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formSessionJsonMeta = const VerificationMeta(
    'formSessionJson',
  );
  @override
  late final GeneratedColumn<String> formSessionJson = GeneratedColumn<String>(
    'form_session_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    originalFilePath,
    editedFilePath,
    exportedFilePath,
    thumbnailPath,
    pageCount,
    fileSizeBytes,
    status,
    createdAt,
    updatedAt,
    lastOpenedAt,
    annotationsJson,
    formSessionJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<DocumentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('original_file_path')) {
      context.handle(
        _originalFilePathMeta,
        originalFilePath.isAcceptableOrUnknown(
          data['original_file_path']!,
          _originalFilePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalFilePathMeta);
    }
    if (data.containsKey('edited_file_path')) {
      context.handle(
        _editedFilePathMeta,
        editedFilePath.isAcceptableOrUnknown(
          data['edited_file_path']!,
          _editedFilePathMeta,
        ),
      );
    }
    if (data.containsKey('exported_file_path')) {
      context.handle(
        _exportedFilePathMeta,
        exportedFilePath.isAcceptableOrUnknown(
          data['exported_file_path']!,
          _exportedFilePathMeta,
        ),
      );
    }
    if (data.containsKey('thumbnail_path')) {
      context.handle(
        _thumbnailPathMeta,
        thumbnailPath.isAcceptableOrUnknown(
          data['thumbnail_path']!,
          _thumbnailPathMeta,
        ),
      );
    }
    if (data.containsKey('page_count')) {
      context.handle(
        _pageCountMeta,
        pageCount.isAcceptableOrUnknown(data['page_count']!, _pageCountMeta),
      );
    }
    if (data.containsKey('file_size_bytes')) {
      context.handle(
        _fileSizeBytesMeta,
        fileSizeBytes.isAcceptableOrUnknown(
          data['file_size_bytes']!,
          _fileSizeBytesMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('last_opened_at')) {
      context.handle(
        _lastOpenedAtMeta,
        lastOpenedAt.isAcceptableOrUnknown(
          data['last_opened_at']!,
          _lastOpenedAtMeta,
        ),
      );
    }
    if (data.containsKey('annotations_json')) {
      context.handle(
        _annotationsJsonMeta,
        annotationsJson.isAcceptableOrUnknown(
          data['annotations_json']!,
          _annotationsJsonMeta,
        ),
      );
    }
    if (data.containsKey('form_session_json')) {
      context.handle(
        _formSessionJsonMeta,
        formSessionJson.isAcceptableOrUnknown(
          data['form_session_json']!,
          _formSessionJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DocumentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      originalFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_file_path'],
      )!,
      editedFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_file_path'],
      ),
      exportedFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exported_file_path'],
      ),
      thumbnailPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_path'],
      ),
      pageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_count'],
      )!,
      fileSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size_bytes'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      lastOpenedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_opened_at'],
      ),
      annotationsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}annotations_json'],
      ),
      formSessionJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_session_json'],
      ),
    );
  }

  @override
  $DocumentsTableTable createAlias(String alias) {
    return $DocumentsTableTable(attachedDatabase, alias);
  }
}

class DocumentRow extends DataClass implements Insertable<DocumentRow> {
  final String id;
  final String title;
  final String originalFilePath;
  final String? editedFilePath;
  final String? exportedFilePath;
  final String? thumbnailPath;
  final int pageCount;
  final int fileSizeBytes;

  /// Status key: 'original', 'edited', or 'exported'.
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastOpenedAt;

  /// Serialized JSON list of editable [EditorElement] overlays for re-editing.
  final String? annotationsJson;

  /// Serialized JSON snapshot of detected smart-form fields and skip states.
  final String? formSessionJson;
  const DocumentRow({
    required this.id,
    required this.title,
    required this.originalFilePath,
    this.editedFilePath,
    this.exportedFilePath,
    this.thumbnailPath,
    required this.pageCount,
    required this.fileSizeBytes,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.lastOpenedAt,
    this.annotationsJson,
    this.formSessionJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['original_file_path'] = Variable<String>(originalFilePath);
    if (!nullToAbsent || editedFilePath != null) {
      map['edited_file_path'] = Variable<String>(editedFilePath);
    }
    if (!nullToAbsent || exportedFilePath != null) {
      map['exported_file_path'] = Variable<String>(exportedFilePath);
    }
    if (!nullToAbsent || thumbnailPath != null) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath);
    }
    map['page_count'] = Variable<int>(pageCount);
    map['file_size_bytes'] = Variable<int>(fileSizeBytes);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || lastOpenedAt != null) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt);
    }
    if (!nullToAbsent || annotationsJson != null) {
      map['annotations_json'] = Variable<String>(annotationsJson);
    }
    if (!nullToAbsent || formSessionJson != null) {
      map['form_session_json'] = Variable<String>(formSessionJson);
    }
    return map;
  }

  DocumentsTableCompanion toCompanion(bool nullToAbsent) {
    return DocumentsTableCompanion(
      id: Value(id),
      title: Value(title),
      originalFilePath: Value(originalFilePath),
      editedFilePath: editedFilePath == null && nullToAbsent
          ? const Value.absent()
          : Value(editedFilePath),
      exportedFilePath: exportedFilePath == null && nullToAbsent
          ? const Value.absent()
          : Value(exportedFilePath),
      thumbnailPath: thumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailPath),
      pageCount: Value(pageCount),
      fileSizeBytes: Value(fileSizeBytes),
      status: Value(status),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      lastOpenedAt: lastOpenedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastOpenedAt),
      annotationsJson: annotationsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(annotationsJson),
      formSessionJson: formSessionJson == null && nullToAbsent
          ? const Value.absent()
          : Value(formSessionJson),
    );
  }

  factory DocumentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      originalFilePath: serializer.fromJson<String>(json['originalFilePath']),
      editedFilePath: serializer.fromJson<String?>(json['editedFilePath']),
      exportedFilePath: serializer.fromJson<String?>(json['exportedFilePath']),
      thumbnailPath: serializer.fromJson<String?>(json['thumbnailPath']),
      pageCount: serializer.fromJson<int>(json['pageCount']),
      fileSizeBytes: serializer.fromJson<int>(json['fileSizeBytes']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      lastOpenedAt: serializer.fromJson<DateTime?>(json['lastOpenedAt']),
      annotationsJson: serializer.fromJson<String?>(json['annotationsJson']),
      formSessionJson: serializer.fromJson<String?>(json['formSessionJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'originalFilePath': serializer.toJson<String>(originalFilePath),
      'editedFilePath': serializer.toJson<String?>(editedFilePath),
      'exportedFilePath': serializer.toJson<String?>(exportedFilePath),
      'thumbnailPath': serializer.toJson<String?>(thumbnailPath),
      'pageCount': serializer.toJson<int>(pageCount),
      'fileSizeBytes': serializer.toJson<int>(fileSizeBytes),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'lastOpenedAt': serializer.toJson<DateTime?>(lastOpenedAt),
      'annotationsJson': serializer.toJson<String?>(annotationsJson),
      'formSessionJson': serializer.toJson<String?>(formSessionJson),
    };
  }

  DocumentRow copyWith({
    String? id,
    String? title,
    String? originalFilePath,
    Value<String?> editedFilePath = const Value.absent(),
    Value<String?> exportedFilePath = const Value.absent(),
    Value<String?> thumbnailPath = const Value.absent(),
    int? pageCount,
    int? fileSizeBytes,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> lastOpenedAt = const Value.absent(),
    Value<String?> annotationsJson = const Value.absent(),
    Value<String?> formSessionJson = const Value.absent(),
  }) => DocumentRow(
    id: id ?? this.id,
    title: title ?? this.title,
    originalFilePath: originalFilePath ?? this.originalFilePath,
    editedFilePath: editedFilePath.present
        ? editedFilePath.value
        : this.editedFilePath,
    exportedFilePath: exportedFilePath.present
        ? exportedFilePath.value
        : this.exportedFilePath,
    thumbnailPath: thumbnailPath.present
        ? thumbnailPath.value
        : this.thumbnailPath,
    pageCount: pageCount ?? this.pageCount,
    fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    lastOpenedAt: lastOpenedAt.present ? lastOpenedAt.value : this.lastOpenedAt,
    annotationsJson: annotationsJson.present
        ? annotationsJson.value
        : this.annotationsJson,
    formSessionJson: formSessionJson.present
        ? formSessionJson.value
        : this.formSessionJson,
  );
  DocumentRow copyWithCompanion(DocumentsTableCompanion data) {
    return DocumentRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      originalFilePath: data.originalFilePath.present
          ? data.originalFilePath.value
          : this.originalFilePath,
      editedFilePath: data.editedFilePath.present
          ? data.editedFilePath.value
          : this.editedFilePath,
      exportedFilePath: data.exportedFilePath.present
          ? data.exportedFilePath.value
          : this.exportedFilePath,
      thumbnailPath: data.thumbnailPath.present
          ? data.thumbnailPath.value
          : this.thumbnailPath,
      pageCount: data.pageCount.present ? data.pageCount.value : this.pageCount,
      fileSizeBytes: data.fileSizeBytes.present
          ? data.fileSizeBytes.value
          : this.fileSizeBytes,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      lastOpenedAt: data.lastOpenedAt.present
          ? data.lastOpenedAt.value
          : this.lastOpenedAt,
      annotationsJson: data.annotationsJson.present
          ? data.annotationsJson.value
          : this.annotationsJson,
      formSessionJson: data.formSessionJson.present
          ? data.formSessionJson.value
          : this.formSessionJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('originalFilePath: $originalFilePath, ')
          ..write('editedFilePath: $editedFilePath, ')
          ..write('exportedFilePath: $exportedFilePath, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('pageCount: $pageCount, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('annotationsJson: $annotationsJson, ')
          ..write('formSessionJson: $formSessionJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    originalFilePath,
    editedFilePath,
    exportedFilePath,
    thumbnailPath,
    pageCount,
    fileSizeBytes,
    status,
    createdAt,
    updatedAt,
    lastOpenedAt,
    annotationsJson,
    formSessionJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.originalFilePath == this.originalFilePath &&
          other.editedFilePath == this.editedFilePath &&
          other.exportedFilePath == this.exportedFilePath &&
          other.thumbnailPath == this.thumbnailPath &&
          other.pageCount == this.pageCount &&
          other.fileSizeBytes == this.fileSizeBytes &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.lastOpenedAt == this.lastOpenedAt &&
          other.annotationsJson == this.annotationsJson &&
          other.formSessionJson == this.formSessionJson);
}

class DocumentsTableCompanion extends UpdateCompanion<DocumentRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> originalFilePath;
  final Value<String?> editedFilePath;
  final Value<String?> exportedFilePath;
  final Value<String?> thumbnailPath;
  final Value<int> pageCount;
  final Value<int> fileSizeBytes;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> lastOpenedAt;
  final Value<String?> annotationsJson;
  final Value<String?> formSessionJson;
  final Value<int> rowid;
  const DocumentsTableCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.originalFilePath = const Value.absent(),
    this.editedFilePath = const Value.absent(),
    this.exportedFilePath = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
    this.annotationsJson = const Value.absent(),
    this.formSessionJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DocumentsTableCompanion.insert({
    required String id,
    required String title,
    required String originalFilePath,
    this.editedFilePath = const Value.absent(),
    this.exportedFilePath = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.status = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.lastOpenedAt = const Value.absent(),
    this.annotationsJson = const Value.absent(),
    this.formSessionJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       originalFilePath = Value(originalFilePath),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DocumentRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? originalFilePath,
    Expression<String>? editedFilePath,
    Expression<String>? exportedFilePath,
    Expression<String>? thumbnailPath,
    Expression<int>? pageCount,
    Expression<int>? fileSizeBytes,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? lastOpenedAt,
    Expression<String>? annotationsJson,
    Expression<String>? formSessionJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (originalFilePath != null) 'original_file_path': originalFilePath,
      if (editedFilePath != null) 'edited_file_path': editedFilePath,
      if (exportedFilePath != null) 'exported_file_path': exportedFilePath,
      if (thumbnailPath != null) 'thumbnail_path': thumbnailPath,
      if (pageCount != null) 'page_count': pageCount,
      if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (lastOpenedAt != null) 'last_opened_at': lastOpenedAt,
      if (annotationsJson != null) 'annotations_json': annotationsJson,
      if (formSessionJson != null) 'form_session_json': formSessionJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DocumentsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? originalFilePath,
    Value<String?>? editedFilePath,
    Value<String?>? exportedFilePath,
    Value<String?>? thumbnailPath,
    Value<int>? pageCount,
    Value<int>? fileSizeBytes,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? lastOpenedAt,
    Value<String?>? annotationsJson,
    Value<String?>? formSessionJson,
    Value<int>? rowid,
  }) {
    return DocumentsTableCompanion(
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
      formSessionJson: formSessionJson ?? this.formSessionJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (originalFilePath.present) {
      map['original_file_path'] = Variable<String>(originalFilePath.value);
    }
    if (editedFilePath.present) {
      map['edited_file_path'] = Variable<String>(editedFilePath.value);
    }
    if (exportedFilePath.present) {
      map['exported_file_path'] = Variable<String>(exportedFilePath.value);
    }
    if (thumbnailPath.present) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath.value);
    }
    if (pageCount.present) {
      map['page_count'] = Variable<int>(pageCount.value);
    }
    if (fileSizeBytes.present) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (lastOpenedAt.present) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt.value);
    }
    if (annotationsJson.present) {
      map['annotations_json'] = Variable<String>(annotationsJson.value);
    }
    if (formSessionJson.present) {
      map['form_session_json'] = Variable<String>(formSessionJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentsTableCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('originalFilePath: $originalFilePath, ')
          ..write('editedFilePath: $editedFilePath, ')
          ..write('exportedFilePath: $exportedFilePath, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('pageCount: $pageCount, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('annotationsJson: $annotationsJson, ')
          ..write('formSessionJson: $formSessionJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecipientsTableTable extends RecipientsTable
    with TableInfo<$RecipientsTableTable, RecipientRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipientsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 160,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _channelMeta = const VerificationMeta(
    'channel',
  );
  @override
  late final GeneratedColumn<String> channel = GeneratedColumn<String>(
    'channel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contactValueMeta = const VerificationMeta(
    'contactValue',
  );
  @override
  late final GeneratedColumn<String> contactValue = GeneratedColumn<String>(
    'contact_value',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 255,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _preferredEmailAppMeta = const VerificationMeta(
    'preferredEmailApp',
  );
  @override
  late final GeneratedColumn<String> preferredEmailApp =
      GeneratedColumn<String>(
        'preferred_email_app',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _shareCountMeta = const VerificationMeta(
    'shareCount',
  );
  @override
  late final GeneratedColumn<int> shareCount = GeneratedColumn<int>(
    'share_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSharedAtMeta = const VerificationMeta(
    'lastSharedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSharedAt = GeneratedColumn<DateTime>(
    'last_shared_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    channel,
    contactValue,
    email,
    phone,
    preferredEmailApp,
    notes,
    isFavorite,
    shareCount,
    createdAt,
    updatedAt,
    lastSharedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipients';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecipientRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('channel')) {
      context.handle(
        _channelMeta,
        channel.isAcceptableOrUnknown(data['channel']!, _channelMeta),
      );
    } else if (isInserting) {
      context.missing(_channelMeta);
    }
    if (data.containsKey('contact_value')) {
      context.handle(
        _contactValueMeta,
        contactValue.isAcceptableOrUnknown(
          data['contact_value']!,
          _contactValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contactValueMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('preferred_email_app')) {
      context.handle(
        _preferredEmailAppMeta,
        preferredEmailApp.isAcceptableOrUnknown(
          data['preferred_email_app']!,
          _preferredEmailAppMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('share_count')) {
      context.handle(
        _shareCountMeta,
        shareCount.isAcceptableOrUnknown(data['share_count']!, _shareCountMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('last_shared_at')) {
      context.handle(
        _lastSharedAtMeta,
        lastSharedAt.isAcceptableOrUnknown(
          data['last_shared_at']!,
          _lastSharedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecipientRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecipientRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      channel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}channel'],
      )!,
      contactValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contact_value'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      preferredEmailApp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_email_app'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      shareCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}share_count'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      lastSharedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_shared_at'],
      ),
    );
  }

  @override
  $RecipientsTableTable createAlias(String alias) {
    return $RecipientsTableTable(attachedDatabase, alias);
  }
}

class RecipientRow extends DataClass implements Insertable<RecipientRow> {
  final String id;
  final String displayName;

  /// Preferred channel key: 'email', 'whatsapp', or 'other'.
  final String channel;

  /// Primary contact summary kept for backward compatibility with v1 rows.
  final String contactValue;

  /// Optional email address (at least one of [email] or [phone] is required).
  final String? email;

  /// Optional phone number (at least one of [email] or [phone] is required).
  final String? phone;

  /// Optional preferred email app key ('any', 'gmail', 'outlook').
  final String? preferredEmailApp;
  final String? notes;
  final bool isFavorite;

  /// Incremented only when the user explicitly confirms completing a share.
  final int shareCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastSharedAt;
  const RecipientRow({
    required this.id,
    required this.displayName,
    required this.channel,
    required this.contactValue,
    this.email,
    this.phone,
    this.preferredEmailApp,
    this.notes,
    required this.isFavorite,
    required this.shareCount,
    required this.createdAt,
    required this.updatedAt,
    this.lastSharedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['display_name'] = Variable<String>(displayName);
    map['channel'] = Variable<String>(channel);
    map['contact_value'] = Variable<String>(contactValue);
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || preferredEmailApp != null) {
      map['preferred_email_app'] = Variable<String>(preferredEmailApp);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['share_count'] = Variable<int>(shareCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || lastSharedAt != null) {
      map['last_shared_at'] = Variable<DateTime>(lastSharedAt);
    }
    return map;
  }

  RecipientsTableCompanion toCompanion(bool nullToAbsent) {
    return RecipientsTableCompanion(
      id: Value(id),
      displayName: Value(displayName),
      channel: Value(channel),
      contactValue: Value(contactValue),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      preferredEmailApp: preferredEmailApp == null && nullToAbsent
          ? const Value.absent()
          : Value(preferredEmailApp),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      isFavorite: Value(isFavorite),
      shareCount: Value(shareCount),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      lastSharedAt: lastSharedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSharedAt),
    );
  }

  factory RecipientRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecipientRow(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      channel: serializer.fromJson<String>(json['channel']),
      contactValue: serializer.fromJson<String>(json['contactValue']),
      email: serializer.fromJson<String?>(json['email']),
      phone: serializer.fromJson<String?>(json['phone']),
      preferredEmailApp: serializer.fromJson<String?>(
        json['preferredEmailApp'],
      ),
      notes: serializer.fromJson<String?>(json['notes']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      shareCount: serializer.fromJson<int>(json['shareCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      lastSharedAt: serializer.fromJson<DateTime?>(json['lastSharedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String>(displayName),
      'channel': serializer.toJson<String>(channel),
      'contactValue': serializer.toJson<String>(contactValue),
      'email': serializer.toJson<String?>(email),
      'phone': serializer.toJson<String?>(phone),
      'preferredEmailApp': serializer.toJson<String?>(preferredEmailApp),
      'notes': serializer.toJson<String?>(notes),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'shareCount': serializer.toJson<int>(shareCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'lastSharedAt': serializer.toJson<DateTime?>(lastSharedAt),
    };
  }

  RecipientRow copyWith({
    String? id,
    String? displayName,
    String? channel,
    String? contactValue,
    Value<String?> email = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    Value<String?> preferredEmailApp = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    bool? isFavorite,
    int? shareCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> lastSharedAt = const Value.absent(),
  }) => RecipientRow(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    channel: channel ?? this.channel,
    contactValue: contactValue ?? this.contactValue,
    email: email.present ? email.value : this.email,
    phone: phone.present ? phone.value : this.phone,
    preferredEmailApp: preferredEmailApp.present
        ? preferredEmailApp.value
        : this.preferredEmailApp,
    notes: notes.present ? notes.value : this.notes,
    isFavorite: isFavorite ?? this.isFavorite,
    shareCount: shareCount ?? this.shareCount,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    lastSharedAt: lastSharedAt.present ? lastSharedAt.value : this.lastSharedAt,
  );
  RecipientRow copyWithCompanion(RecipientsTableCompanion data) {
    return RecipientRow(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      channel: data.channel.present ? data.channel.value : this.channel,
      contactValue: data.contactValue.present
          ? data.contactValue.value
          : this.contactValue,
      email: data.email.present ? data.email.value : this.email,
      phone: data.phone.present ? data.phone.value : this.phone,
      preferredEmailApp: data.preferredEmailApp.present
          ? data.preferredEmailApp.value
          : this.preferredEmailApp,
      notes: data.notes.present ? data.notes.value : this.notes,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      shareCount: data.shareCount.present
          ? data.shareCount.value
          : this.shareCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      lastSharedAt: data.lastSharedAt.present
          ? data.lastSharedAt.value
          : this.lastSharedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecipientRow(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('channel: $channel, ')
          ..write('contactValue: $contactValue, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('preferredEmailApp: $preferredEmailApp, ')
          ..write('notes: $notes, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('shareCount: $shareCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastSharedAt: $lastSharedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    channel,
    contactValue,
    email,
    phone,
    preferredEmailApp,
    notes,
    isFavorite,
    shareCount,
    createdAt,
    updatedAt,
    lastSharedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecipientRow &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.channel == this.channel &&
          other.contactValue == this.contactValue &&
          other.email == this.email &&
          other.phone == this.phone &&
          other.preferredEmailApp == this.preferredEmailApp &&
          other.notes == this.notes &&
          other.isFavorite == this.isFavorite &&
          other.shareCount == this.shareCount &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.lastSharedAt == this.lastSharedAt);
}

class RecipientsTableCompanion extends UpdateCompanion<RecipientRow> {
  final Value<String> id;
  final Value<String> displayName;
  final Value<String> channel;
  final Value<String> contactValue;
  final Value<String?> email;
  final Value<String?> phone;
  final Value<String?> preferredEmailApp;
  final Value<String?> notes;
  final Value<bool> isFavorite;
  final Value<int> shareCount;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> lastSharedAt;
  final Value<int> rowid;
  const RecipientsTableCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.channel = const Value.absent(),
    this.contactValue = const Value.absent(),
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.preferredEmailApp = const Value.absent(),
    this.notes = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.shareCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastSharedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecipientsTableCompanion.insert({
    required String id,
    required String displayName,
    required String channel,
    required String contactValue,
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.preferredEmailApp = const Value.absent(),
    this.notes = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.shareCount = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.lastSharedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName),
       channel = Value(channel),
       contactValue = Value(contactValue),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<RecipientRow> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<String>? channel,
    Expression<String>? contactValue,
    Expression<String>? email,
    Expression<String>? phone,
    Expression<String>? preferredEmailApp,
    Expression<String>? notes,
    Expression<bool>? isFavorite,
    Expression<int>? shareCount,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? lastSharedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (channel != null) 'channel': channel,
      if (contactValue != null) 'contact_value': contactValue,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
      if (preferredEmailApp != null) 'preferred_email_app': preferredEmailApp,
      if (notes != null) 'notes': notes,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (shareCount != null) 'share_count': shareCount,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (lastSharedAt != null) 'last_shared_at': lastSharedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecipientsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? displayName,
    Value<String>? channel,
    Value<String>? contactValue,
    Value<String?>? email,
    Value<String?>? phone,
    Value<String?>? preferredEmailApp,
    Value<String?>? notes,
    Value<bool>? isFavorite,
    Value<int>? shareCount,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? lastSharedAt,
    Value<int>? rowid,
  }) {
    return RecipientsTableCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      channel: channel ?? this.channel,
      contactValue: contactValue ?? this.contactValue,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      preferredEmailApp: preferredEmailApp ?? this.preferredEmailApp,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
      shareCount: shareCount ?? this.shareCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastSharedAt: lastSharedAt ?? this.lastSharedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (channel.present) {
      map['channel'] = Variable<String>(channel.value);
    }
    if (contactValue.present) {
      map['contact_value'] = Variable<String>(contactValue.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (preferredEmailApp.present) {
      map['preferred_email_app'] = Variable<String>(preferredEmailApp.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (shareCount.present) {
      map['share_count'] = Variable<int>(shareCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (lastSharedAt.present) {
      map['last_shared_at'] = Variable<DateTime>(lastSharedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipientsTableCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('channel: $channel, ')
          ..write('contactValue: $contactValue, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('preferredEmailApp: $preferredEmailApp, ')
          ..write('notes: $notes, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('shareCount: $shareCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastSharedAt: $lastSharedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShareHistoryTableTable extends ShareHistoryTable
    with TableInfo<$ShareHistoryTableTable, ShareHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShareHistoryTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES documents (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _recipientIdMeta = const VerificationMeta(
    'recipientId',
  );
  @override
  late final GeneratedColumn<String> recipientId = GeneratedColumn<String>(
    'recipient_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recipients (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _channelMeta = const VerificationMeta(
    'channel',
  );
  @override
  late final GeneratedColumn<String> channel = GeneratedColumn<String>(
    'channel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipientSnapshotMeta = const VerificationMeta(
    'recipientSnapshot',
  );
  @override
  late final GeneratedColumn<String> recipientSnapshot =
      GeneratedColumn<String>(
        'recipient_snapshot',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _documentTitleSnapshotMeta =
      const VerificationMeta('documentTitleSnapshot');
  @override
  late final GeneratedColumn<String> documentTitleSnapshot =
      GeneratedColumn<String>(
        'document_title_snapshot',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _documentVersionMeta = const VerificationMeta(
    'documentVersion',
  );
  @override
  late final GeneratedColumn<String> documentVersion = GeneratedColumn<String>(
    'document_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('original'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('prepared'),
  );
  static const VerificationMeta _sharedFilePathMeta = const VerificationMeta(
    'sharedFilePath',
  );
  @override
  late final GeneratedColumn<String> sharedFilePath = GeneratedColumn<String>(
    'shared_file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sharedAtMeta = const VerificationMeta(
    'sharedAt',
  );
  @override
  late final GeneratedColumn<DateTime> sharedAt = GeneratedColumn<DateTime>(
    'shared_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confirmedAtMeta = const VerificationMeta(
    'confirmedAt',
  );
  @override
  late final GeneratedColumn<DateTime> confirmedAt = GeneratedColumn<DateTime>(
    'confirmed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    documentId,
    recipientId,
    channel,
    recipientSnapshot,
    documentTitleSnapshot,
    documentVersion,
    status,
    sharedFilePath,
    sharedAt,
    confirmedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'share_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShareHistoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('recipient_id')) {
      context.handle(
        _recipientIdMeta,
        recipientId.isAcceptableOrUnknown(
          data['recipient_id']!,
          _recipientIdMeta,
        ),
      );
    }
    if (data.containsKey('channel')) {
      context.handle(
        _channelMeta,
        channel.isAcceptableOrUnknown(data['channel']!, _channelMeta),
      );
    } else if (isInserting) {
      context.missing(_channelMeta);
    }
    if (data.containsKey('recipient_snapshot')) {
      context.handle(
        _recipientSnapshotMeta,
        recipientSnapshot.isAcceptableOrUnknown(
          data['recipient_snapshot']!,
          _recipientSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recipientSnapshotMeta);
    }
    if (data.containsKey('document_title_snapshot')) {
      context.handle(
        _documentTitleSnapshotMeta,
        documentTitleSnapshot.isAcceptableOrUnknown(
          data['document_title_snapshot']!,
          _documentTitleSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('document_version')) {
      context.handle(
        _documentVersionMeta,
        documentVersion.isAcceptableOrUnknown(
          data['document_version']!,
          _documentVersionMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('shared_file_path')) {
      context.handle(
        _sharedFilePathMeta,
        sharedFilePath.isAcceptableOrUnknown(
          data['shared_file_path']!,
          _sharedFilePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sharedFilePathMeta);
    }
    if (data.containsKey('shared_at')) {
      context.handle(
        _sharedAtMeta,
        sharedAt.isAcceptableOrUnknown(data['shared_at']!, _sharedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_sharedAtMeta);
    }
    if (data.containsKey('confirmed_at')) {
      context.handle(
        _confirmedAtMeta,
        confirmedAt.isAcceptableOrUnknown(
          data['confirmed_at']!,
          _confirmedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShareHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShareHistoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_id'],
      )!,
      recipientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_id'],
      ),
      channel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}channel'],
      )!,
      recipientSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_snapshot'],
      )!,
      documentTitleSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_title_snapshot'],
      )!,
      documentVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_version'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      sharedFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shared_file_path'],
      )!,
      sharedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}shared_at'],
      )!,
      confirmedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}confirmed_at'],
      ),
    );
  }

  @override
  $ShareHistoryTableTable createAlias(String alias) {
    return $ShareHistoryTableTable(attachedDatabase, alias);
  }
}

class ShareHistoryRow extends DataClass implements Insertable<ShareHistoryRow> {
  final String id;
  final String documentId;
  final String? recipientId;

  /// Channel key: 'email', 'whatsapp', or 'other'.
  final String channel;

  /// Human-readable recipient snapshot preserved if a saved recipient is deleted.
  final String recipientSnapshot;

  /// Document title snapshot for fast, readable history display.
  final String documentTitleSnapshot;

  /// Version key: 'original' or 'edited'.
  final String documentVersion;

  /// Status key: 'prepared', 'user_confirmed', or 'cancelled'.
  final String status;
  final String sharedFilePath;
  final DateTime sharedAt;
  final DateTime? confirmedAt;
  const ShareHistoryRow({
    required this.id,
    required this.documentId,
    this.recipientId,
    required this.channel,
    required this.recipientSnapshot,
    required this.documentTitleSnapshot,
    required this.documentVersion,
    required this.status,
    required this.sharedFilePath,
    required this.sharedAt,
    this.confirmedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['document_id'] = Variable<String>(documentId);
    if (!nullToAbsent || recipientId != null) {
      map['recipient_id'] = Variable<String>(recipientId);
    }
    map['channel'] = Variable<String>(channel);
    map['recipient_snapshot'] = Variable<String>(recipientSnapshot);
    map['document_title_snapshot'] = Variable<String>(documentTitleSnapshot);
    map['document_version'] = Variable<String>(documentVersion);
    map['status'] = Variable<String>(status);
    map['shared_file_path'] = Variable<String>(sharedFilePath);
    map['shared_at'] = Variable<DateTime>(sharedAt);
    if (!nullToAbsent || confirmedAt != null) {
      map['confirmed_at'] = Variable<DateTime>(confirmedAt);
    }
    return map;
  }

  ShareHistoryTableCompanion toCompanion(bool nullToAbsent) {
    return ShareHistoryTableCompanion(
      id: Value(id),
      documentId: Value(documentId),
      recipientId: recipientId == null && nullToAbsent
          ? const Value.absent()
          : Value(recipientId),
      channel: Value(channel),
      recipientSnapshot: Value(recipientSnapshot),
      documentTitleSnapshot: Value(documentTitleSnapshot),
      documentVersion: Value(documentVersion),
      status: Value(status),
      sharedFilePath: Value(sharedFilePath),
      sharedAt: Value(sharedAt),
      confirmedAt: confirmedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(confirmedAt),
    );
  }

  factory ShareHistoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShareHistoryRow(
      id: serializer.fromJson<String>(json['id']),
      documentId: serializer.fromJson<String>(json['documentId']),
      recipientId: serializer.fromJson<String?>(json['recipientId']),
      channel: serializer.fromJson<String>(json['channel']),
      recipientSnapshot: serializer.fromJson<String>(json['recipientSnapshot']),
      documentTitleSnapshot: serializer.fromJson<String>(
        json['documentTitleSnapshot'],
      ),
      documentVersion: serializer.fromJson<String>(json['documentVersion']),
      status: serializer.fromJson<String>(json['status']),
      sharedFilePath: serializer.fromJson<String>(json['sharedFilePath']),
      sharedAt: serializer.fromJson<DateTime>(json['sharedAt']),
      confirmedAt: serializer.fromJson<DateTime?>(json['confirmedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'documentId': serializer.toJson<String>(documentId),
      'recipientId': serializer.toJson<String?>(recipientId),
      'channel': serializer.toJson<String>(channel),
      'recipientSnapshot': serializer.toJson<String>(recipientSnapshot),
      'documentTitleSnapshot': serializer.toJson<String>(documentTitleSnapshot),
      'documentVersion': serializer.toJson<String>(documentVersion),
      'status': serializer.toJson<String>(status),
      'sharedFilePath': serializer.toJson<String>(sharedFilePath),
      'sharedAt': serializer.toJson<DateTime>(sharedAt),
      'confirmedAt': serializer.toJson<DateTime?>(confirmedAt),
    };
  }

  ShareHistoryRow copyWith({
    String? id,
    String? documentId,
    Value<String?> recipientId = const Value.absent(),
    String? channel,
    String? recipientSnapshot,
    String? documentTitleSnapshot,
    String? documentVersion,
    String? status,
    String? sharedFilePath,
    DateTime? sharedAt,
    Value<DateTime?> confirmedAt = const Value.absent(),
  }) => ShareHistoryRow(
    id: id ?? this.id,
    documentId: documentId ?? this.documentId,
    recipientId: recipientId.present ? recipientId.value : this.recipientId,
    channel: channel ?? this.channel,
    recipientSnapshot: recipientSnapshot ?? this.recipientSnapshot,
    documentTitleSnapshot: documentTitleSnapshot ?? this.documentTitleSnapshot,
    documentVersion: documentVersion ?? this.documentVersion,
    status: status ?? this.status,
    sharedFilePath: sharedFilePath ?? this.sharedFilePath,
    sharedAt: sharedAt ?? this.sharedAt,
    confirmedAt: confirmedAt.present ? confirmedAt.value : this.confirmedAt,
  );
  ShareHistoryRow copyWithCompanion(ShareHistoryTableCompanion data) {
    return ShareHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      recipientId: data.recipientId.present
          ? data.recipientId.value
          : this.recipientId,
      channel: data.channel.present ? data.channel.value : this.channel,
      recipientSnapshot: data.recipientSnapshot.present
          ? data.recipientSnapshot.value
          : this.recipientSnapshot,
      documentTitleSnapshot: data.documentTitleSnapshot.present
          ? data.documentTitleSnapshot.value
          : this.documentTitleSnapshot,
      documentVersion: data.documentVersion.present
          ? data.documentVersion.value
          : this.documentVersion,
      status: data.status.present ? data.status.value : this.status,
      sharedFilePath: data.sharedFilePath.present
          ? data.sharedFilePath.value
          : this.sharedFilePath,
      sharedAt: data.sharedAt.present ? data.sharedAt.value : this.sharedAt,
      confirmedAt: data.confirmedAt.present
          ? data.confirmedAt.value
          : this.confirmedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShareHistoryRow(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('recipientId: $recipientId, ')
          ..write('channel: $channel, ')
          ..write('recipientSnapshot: $recipientSnapshot, ')
          ..write('documentTitleSnapshot: $documentTitleSnapshot, ')
          ..write('documentVersion: $documentVersion, ')
          ..write('status: $status, ')
          ..write('sharedFilePath: $sharedFilePath, ')
          ..write('sharedAt: $sharedAt, ')
          ..write('confirmedAt: $confirmedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    documentId,
    recipientId,
    channel,
    recipientSnapshot,
    documentTitleSnapshot,
    documentVersion,
    status,
    sharedFilePath,
    sharedAt,
    confirmedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShareHistoryRow &&
          other.id == this.id &&
          other.documentId == this.documentId &&
          other.recipientId == this.recipientId &&
          other.channel == this.channel &&
          other.recipientSnapshot == this.recipientSnapshot &&
          other.documentTitleSnapshot == this.documentTitleSnapshot &&
          other.documentVersion == this.documentVersion &&
          other.status == this.status &&
          other.sharedFilePath == this.sharedFilePath &&
          other.sharedAt == this.sharedAt &&
          other.confirmedAt == this.confirmedAt);
}

class ShareHistoryTableCompanion extends UpdateCompanion<ShareHistoryRow> {
  final Value<String> id;
  final Value<String> documentId;
  final Value<String?> recipientId;
  final Value<String> channel;
  final Value<String> recipientSnapshot;
  final Value<String> documentTitleSnapshot;
  final Value<String> documentVersion;
  final Value<String> status;
  final Value<String> sharedFilePath;
  final Value<DateTime> sharedAt;
  final Value<DateTime?> confirmedAt;
  final Value<int> rowid;
  const ShareHistoryTableCompanion({
    this.id = const Value.absent(),
    this.documentId = const Value.absent(),
    this.recipientId = const Value.absent(),
    this.channel = const Value.absent(),
    this.recipientSnapshot = const Value.absent(),
    this.documentTitleSnapshot = const Value.absent(),
    this.documentVersion = const Value.absent(),
    this.status = const Value.absent(),
    this.sharedFilePath = const Value.absent(),
    this.sharedAt = const Value.absent(),
    this.confirmedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShareHistoryTableCompanion.insert({
    required String id,
    required String documentId,
    this.recipientId = const Value.absent(),
    required String channel,
    required String recipientSnapshot,
    this.documentTitleSnapshot = const Value.absent(),
    this.documentVersion = const Value.absent(),
    this.status = const Value.absent(),
    required String sharedFilePath,
    required DateTime sharedAt,
    this.confirmedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       documentId = Value(documentId),
       channel = Value(channel),
       recipientSnapshot = Value(recipientSnapshot),
       sharedFilePath = Value(sharedFilePath),
       sharedAt = Value(sharedAt);
  static Insertable<ShareHistoryRow> custom({
    Expression<String>? id,
    Expression<String>? documentId,
    Expression<String>? recipientId,
    Expression<String>? channel,
    Expression<String>? recipientSnapshot,
    Expression<String>? documentTitleSnapshot,
    Expression<String>? documentVersion,
    Expression<String>? status,
    Expression<String>? sharedFilePath,
    Expression<DateTime>? sharedAt,
    Expression<DateTime>? confirmedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (documentId != null) 'document_id': documentId,
      if (recipientId != null) 'recipient_id': recipientId,
      if (channel != null) 'channel': channel,
      if (recipientSnapshot != null) 'recipient_snapshot': recipientSnapshot,
      if (documentTitleSnapshot != null)
        'document_title_snapshot': documentTitleSnapshot,
      if (documentVersion != null) 'document_version': documentVersion,
      if (status != null) 'status': status,
      if (sharedFilePath != null) 'shared_file_path': sharedFilePath,
      if (sharedAt != null) 'shared_at': sharedAt,
      if (confirmedAt != null) 'confirmed_at': confirmedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShareHistoryTableCompanion copyWith({
    Value<String>? id,
    Value<String>? documentId,
    Value<String?>? recipientId,
    Value<String>? channel,
    Value<String>? recipientSnapshot,
    Value<String>? documentTitleSnapshot,
    Value<String>? documentVersion,
    Value<String>? status,
    Value<String>? sharedFilePath,
    Value<DateTime>? sharedAt,
    Value<DateTime?>? confirmedAt,
    Value<int>? rowid,
  }) {
    return ShareHistoryTableCompanion(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      recipientId: recipientId ?? this.recipientId,
      channel: channel ?? this.channel,
      recipientSnapshot: recipientSnapshot ?? this.recipientSnapshot,
      documentTitleSnapshot:
          documentTitleSnapshot ?? this.documentTitleSnapshot,
      documentVersion: documentVersion ?? this.documentVersion,
      status: status ?? this.status,
      sharedFilePath: sharedFilePath ?? this.sharedFilePath,
      sharedAt: sharedAt ?? this.sharedAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (recipientId.present) {
      map['recipient_id'] = Variable<String>(recipientId.value);
    }
    if (channel.present) {
      map['channel'] = Variable<String>(channel.value);
    }
    if (recipientSnapshot.present) {
      map['recipient_snapshot'] = Variable<String>(recipientSnapshot.value);
    }
    if (documentTitleSnapshot.present) {
      map['document_title_snapshot'] = Variable<String>(
        documentTitleSnapshot.value,
      );
    }
    if (documentVersion.present) {
      map['document_version'] = Variable<String>(documentVersion.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (sharedFilePath.present) {
      map['shared_file_path'] = Variable<String>(sharedFilePath.value);
    }
    if (sharedAt.present) {
      map['shared_at'] = Variable<DateTime>(sharedAt.value);
    }
    if (confirmedAt.present) {
      map['confirmed_at'] = Variable<DateTime>(confirmedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShareHistoryTableCompanion(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('recipientId: $recipientId, ')
          ..write('channel: $channel, ')
          ..write('recipientSnapshot: $recipientSnapshot, ')
          ..write('documentTitleSnapshot: $documentTitleSnapshot, ')
          ..write('documentVersion: $documentVersion, ')
          ..write('status: $status, ')
          ..write('sharedFilePath: $sharedFilePath, ')
          ..write('sharedAt: $sharedAt, ')
          ..write('confirmedAt: $confirmedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedSignaturesTableTable extends SavedSignaturesTable
    with TableInfo<$SavedSignaturesTableTable, SavedSignatureRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedSignaturesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    label,
    imagePath,
    isDefault,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_signatures';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedSignatureRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    } else if (isInserting) {
      context.missing(_imagePathMeta);
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedSignatureRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedSignatureRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SavedSignaturesTableTable createAlias(String alias) {
    return $SavedSignaturesTableTable(attachedDatabase, alias);
  }
}

class SavedSignatureRow extends DataClass
    implements Insertable<SavedSignatureRow> {
  final String id;
  final String label;
  final String imagePath;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SavedSignatureRow({
    required this.id,
    required this.label,
    required this.imagePath,
    required this.isDefault,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['label'] = Variable<String>(label);
    map['image_path'] = Variable<String>(imagePath);
    map['is_default'] = Variable<bool>(isDefault);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SavedSignaturesTableCompanion toCompanion(bool nullToAbsent) {
    return SavedSignaturesTableCompanion(
      id: Value(id),
      label: Value(label),
      imagePath: Value(imagePath),
      isDefault: Value(isDefault),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SavedSignatureRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedSignatureRow(
      id: serializer.fromJson<String>(json['id']),
      label: serializer.fromJson<String>(json['label']),
      imagePath: serializer.fromJson<String>(json['imagePath']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'label': serializer.toJson<String>(label),
      'imagePath': serializer.toJson<String>(imagePath),
      'isDefault': serializer.toJson<bool>(isDefault),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SavedSignatureRow copyWith({
    String? id,
    String? label,
    String? imagePath,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SavedSignatureRow(
    id: id ?? this.id,
    label: label ?? this.label,
    imagePath: imagePath ?? this.imagePath,
    isDefault: isDefault ?? this.isDefault,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SavedSignatureRow copyWithCompanion(SavedSignaturesTableCompanion data) {
    return SavedSignatureRow(
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedSignatureRow(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('imagePath: $imagePath, ')
          ..write('isDefault: $isDefault, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, label, imagePath, isDefault, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedSignatureRow &&
          other.id == this.id &&
          other.label == this.label &&
          other.imagePath == this.imagePath &&
          other.isDefault == this.isDefault &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SavedSignaturesTableCompanion extends UpdateCompanion<SavedSignatureRow> {
  final Value<String> id;
  final Value<String> label;
  final Value<String> imagePath;
  final Value<bool> isDefault;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SavedSignaturesTableCompanion({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedSignaturesTableCompanion.insert({
    required String id,
    required String label,
    required String imagePath,
    this.isDefault = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       label = Value(label),
       imagePath = Value(imagePath),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<SavedSignatureRow> custom({
    Expression<String>? id,
    Expression<String>? label,
    Expression<String>? imagePath,
    Expression<bool>? isDefault,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (label != null) 'label': label,
      if (imagePath != null) 'image_path': imagePath,
      if (isDefault != null) 'is_default': isDefault,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedSignaturesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? label,
    Value<String>? imagePath,
    Value<bool>? isDefault,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SavedSignaturesTableCompanion(
      id: id ?? this.id,
      label: label ?? this.label,
      imagePath: imagePath ?? this.imagePath,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedSignaturesTableCompanion(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('imagePath: $imagePath, ')
          ..write('isDefault: $isDefault, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserProfileTableTable extends UserProfileTable
    with TableInfo<$UserProfileTableTable, UserProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfileTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstNameMeta = const VerificationMeta(
    'firstName',
  );
  @override
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
    'first_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _middleNameMeta = const VerificationMeta(
    'middleName',
  );
  @override
  late final GeneratedColumn<String> middleName = GeneratedColumn<String>(
    'middle_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastNameMeta = const VerificationMeta(
    'lastName',
  );
  @override
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
    'last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _streetAddressMeta = const VerificationMeta(
    'streetAddress',
  );
  @override
  late final GeneratedColumn<String> streetAddress = GeneratedColumn<String>(
    'street_address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
    'city',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stateRegionMeta = const VerificationMeta(
    'stateRegion',
  );
  @override
  late final GeneratedColumn<String> stateRegion = GeneratedColumn<String>(
    'state_region',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _postalCodeMeta = const VerificationMeta(
    'postalCode',
  );
  @override
  late final GeneratedColumn<String> postalCode = GeneratedColumn<String>(
    'postal_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countryMeta = const VerificationMeta(
    'country',
  );
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateOfBirthMeta = const VerificationMeta(
    'dateOfBirth',
  );
  @override
  late final GeneratedColumn<String> dateOfBirth = GeneratedColumn<String>(
    'date_of_birth',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customFieldsJsonMeta = const VerificationMeta(
    'customFieldsJson',
  );
  @override
  late final GeneratedColumn<String> customFieldsJson = GeneratedColumn<String>(
    'custom_fields_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _autofillEnabledMeta = const VerificationMeta(
    'autofillEnabled',
  );
  @override
  late final GeneratedColumn<bool> autofillEnabled = GeneratedColumn<bool>(
    'autofill_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("autofill_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _onboardingCompletedMeta =
      const VerificationMeta('onboardingCompleted');
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
    'onboarding_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reminderDismissedAtMeta =
      const VerificationMeta('reminderDismissedAt');
  @override
  late final GeneratedColumn<DateTime> reminderDismissedAt =
      GeneratedColumn<DateTime>(
        'reminder_dismissed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    firstName,
    middleName,
    lastName,
    fullName,
    email,
    phone,
    streetAddress,
    city,
    stateRegion,
    postalCode,
    country,
    dateOfBirth,
    gender,
    customFieldsJson,
    autofillEnabled,
    onboardingCompleted,
    reminderDismissedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profile';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('first_name')) {
      context.handle(
        _firstNameMeta,
        firstName.isAcceptableOrUnknown(data['first_name']!, _firstNameMeta),
      );
    }
    if (data.containsKey('middle_name')) {
      context.handle(
        _middleNameMeta,
        middleName.isAcceptableOrUnknown(data['middle_name']!, _middleNameMeta),
      );
    }
    if (data.containsKey('last_name')) {
      context.handle(
        _lastNameMeta,
        lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta),
      );
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('street_address')) {
      context.handle(
        _streetAddressMeta,
        streetAddress.isAcceptableOrUnknown(
          data['street_address']!,
          _streetAddressMeta,
        ),
      );
    }
    if (data.containsKey('city')) {
      context.handle(
        _cityMeta,
        city.isAcceptableOrUnknown(data['city']!, _cityMeta),
      );
    }
    if (data.containsKey('state_region')) {
      context.handle(
        _stateRegionMeta,
        stateRegion.isAcceptableOrUnknown(
          data['state_region']!,
          _stateRegionMeta,
        ),
      );
    }
    if (data.containsKey('postal_code')) {
      context.handle(
        _postalCodeMeta,
        postalCode.isAcceptableOrUnknown(data['postal_code']!, _postalCodeMeta),
      );
    }
    if (data.containsKey('country')) {
      context.handle(
        _countryMeta,
        country.isAcceptableOrUnknown(data['country']!, _countryMeta),
      );
    }
    if (data.containsKey('date_of_birth')) {
      context.handle(
        _dateOfBirthMeta,
        dateOfBirth.isAcceptableOrUnknown(
          data['date_of_birth']!,
          _dateOfBirthMeta,
        ),
      );
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    }
    if (data.containsKey('custom_fields_json')) {
      context.handle(
        _customFieldsJsonMeta,
        customFieldsJson.isAcceptableOrUnknown(
          data['custom_fields_json']!,
          _customFieldsJsonMeta,
        ),
      );
    }
    if (data.containsKey('autofill_enabled')) {
      context.handle(
        _autofillEnabledMeta,
        autofillEnabled.isAcceptableOrUnknown(
          data['autofill_enabled']!,
          _autofillEnabledMeta,
        ),
      );
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
        _onboardingCompletedMeta,
        onboardingCompleted.isAcceptableOrUnknown(
          data['onboarding_completed']!,
          _onboardingCompletedMeta,
        ),
      );
    }
    if (data.containsKey('reminder_dismissed_at')) {
      context.handle(
        _reminderDismissedAtMeta,
        reminderDismissedAt.isAcceptableOrUnknown(
          data['reminder_dismissed_at']!,
          _reminderDismissedAtMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      firstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_name'],
      ),
      middleName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}middle_name'],
      ),
      lastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_name'],
      ),
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      streetAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}street_address'],
      ),
      city: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city'],
      ),
      stateRegion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_region'],
      ),
      postalCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}postal_code'],
      ),
      country: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country'],
      ),
      dateOfBirth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_of_birth'],
      ),
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      ),
      customFieldsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_fields_json'],
      ),
      autofillEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}autofill_enabled'],
      )!,
      onboardingCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_completed'],
      )!,
      reminderDismissedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reminder_dismissed_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserProfileTableTable createAlias(String alias) {
    return $UserProfileTableTable(attachedDatabase, alias);
  }
}

class UserProfileRow extends DataClass implements Insertable<UserProfileRow> {
  /// Singleton row key (always `'default'`).
  final String id;
  final String? firstName;
  final String? middleName;
  final String? lastName;
  final String? fullName;
  final String? email;
  final String? phone;
  final String? streetAddress;
  final String? city;
  final String? stateRegion;
  final String? postalCode;
  final String? country;
  final String? dateOfBirth;
  final String? gender;

  /// JSON array of user-defined custom fields: `[{"id","label","value"}, ...]`.
  final String? customFieldsJson;
  final bool autofillEnabled;
  final bool onboardingCompleted;
  final DateTime? reminderDismissedAt;
  final DateTime updatedAt;
  const UserProfileRow({
    required this.id,
    this.firstName,
    this.middleName,
    this.lastName,
    this.fullName,
    this.email,
    this.phone,
    this.streetAddress,
    this.city,
    this.stateRegion,
    this.postalCode,
    this.country,
    this.dateOfBirth,
    this.gender,
    this.customFieldsJson,
    required this.autofillEnabled,
    required this.onboardingCompleted,
    this.reminderDismissedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || firstName != null) {
      map['first_name'] = Variable<String>(firstName);
    }
    if (!nullToAbsent || middleName != null) {
      map['middle_name'] = Variable<String>(middleName);
    }
    if (!nullToAbsent || lastName != null) {
      map['last_name'] = Variable<String>(lastName);
    }
    if (!nullToAbsent || fullName != null) {
      map['full_name'] = Variable<String>(fullName);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || streetAddress != null) {
      map['street_address'] = Variable<String>(streetAddress);
    }
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    if (!nullToAbsent || stateRegion != null) {
      map['state_region'] = Variable<String>(stateRegion);
    }
    if (!nullToAbsent || postalCode != null) {
      map['postal_code'] = Variable<String>(postalCode);
    }
    if (!nullToAbsent || country != null) {
      map['country'] = Variable<String>(country);
    }
    if (!nullToAbsent || dateOfBirth != null) {
      map['date_of_birth'] = Variable<String>(dateOfBirth);
    }
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    if (!nullToAbsent || customFieldsJson != null) {
      map['custom_fields_json'] = Variable<String>(customFieldsJson);
    }
    map['autofill_enabled'] = Variable<bool>(autofillEnabled);
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    if (!nullToAbsent || reminderDismissedAt != null) {
      map['reminder_dismissed_at'] = Variable<DateTime>(reminderDismissedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserProfileTableCompanion toCompanion(bool nullToAbsent) {
    return UserProfileTableCompanion(
      id: Value(id),
      firstName: firstName == null && nullToAbsent
          ? const Value.absent()
          : Value(firstName),
      middleName: middleName == null && nullToAbsent
          ? const Value.absent()
          : Value(middleName),
      lastName: lastName == null && nullToAbsent
          ? const Value.absent()
          : Value(lastName),
      fullName: fullName == null && nullToAbsent
          ? const Value.absent()
          : Value(fullName),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      streetAddress: streetAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(streetAddress),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
      stateRegion: stateRegion == null && nullToAbsent
          ? const Value.absent()
          : Value(stateRegion),
      postalCode: postalCode == null && nullToAbsent
          ? const Value.absent()
          : Value(postalCode),
      country: country == null && nullToAbsent
          ? const Value.absent()
          : Value(country),
      dateOfBirth: dateOfBirth == null && nullToAbsent
          ? const Value.absent()
          : Value(dateOfBirth),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      customFieldsJson: customFieldsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(customFieldsJson),
      autofillEnabled: Value(autofillEnabled),
      onboardingCompleted: Value(onboardingCompleted),
      reminderDismissedAt: reminderDismissedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderDismissedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfileRow(
      id: serializer.fromJson<String>(json['id']),
      firstName: serializer.fromJson<String?>(json['firstName']),
      middleName: serializer.fromJson<String?>(json['middleName']),
      lastName: serializer.fromJson<String?>(json['lastName']),
      fullName: serializer.fromJson<String?>(json['fullName']),
      email: serializer.fromJson<String?>(json['email']),
      phone: serializer.fromJson<String?>(json['phone']),
      streetAddress: serializer.fromJson<String?>(json['streetAddress']),
      city: serializer.fromJson<String?>(json['city']),
      stateRegion: serializer.fromJson<String?>(json['stateRegion']),
      postalCode: serializer.fromJson<String?>(json['postalCode']),
      country: serializer.fromJson<String?>(json['country']),
      dateOfBirth: serializer.fromJson<String?>(json['dateOfBirth']),
      gender: serializer.fromJson<String?>(json['gender']),
      customFieldsJson: serializer.fromJson<String?>(json['customFieldsJson']),
      autofillEnabled: serializer.fromJson<bool>(json['autofillEnabled']),
      onboardingCompleted: serializer.fromJson<bool>(
        json['onboardingCompleted'],
      ),
      reminderDismissedAt: serializer.fromJson<DateTime?>(
        json['reminderDismissedAt'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'firstName': serializer.toJson<String?>(firstName),
      'middleName': serializer.toJson<String?>(middleName),
      'lastName': serializer.toJson<String?>(lastName),
      'fullName': serializer.toJson<String?>(fullName),
      'email': serializer.toJson<String?>(email),
      'phone': serializer.toJson<String?>(phone),
      'streetAddress': serializer.toJson<String?>(streetAddress),
      'city': serializer.toJson<String?>(city),
      'stateRegion': serializer.toJson<String?>(stateRegion),
      'postalCode': serializer.toJson<String?>(postalCode),
      'country': serializer.toJson<String?>(country),
      'dateOfBirth': serializer.toJson<String?>(dateOfBirth),
      'gender': serializer.toJson<String?>(gender),
      'customFieldsJson': serializer.toJson<String?>(customFieldsJson),
      'autofillEnabled': serializer.toJson<bool>(autofillEnabled),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
      'reminderDismissedAt': serializer.toJson<DateTime?>(reminderDismissedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserProfileRow copyWith({
    String? id,
    Value<String?> firstName = const Value.absent(),
    Value<String?> middleName = const Value.absent(),
    Value<String?> lastName = const Value.absent(),
    Value<String?> fullName = const Value.absent(),
    Value<String?> email = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    Value<String?> streetAddress = const Value.absent(),
    Value<String?> city = const Value.absent(),
    Value<String?> stateRegion = const Value.absent(),
    Value<String?> postalCode = const Value.absent(),
    Value<String?> country = const Value.absent(),
    Value<String?> dateOfBirth = const Value.absent(),
    Value<String?> gender = const Value.absent(),
    Value<String?> customFieldsJson = const Value.absent(),
    bool? autofillEnabled,
    bool? onboardingCompleted,
    Value<DateTime?> reminderDismissedAt = const Value.absent(),
    DateTime? updatedAt,
  }) => UserProfileRow(
    id: id ?? this.id,
    firstName: firstName.present ? firstName.value : this.firstName,
    middleName: middleName.present ? middleName.value : this.middleName,
    lastName: lastName.present ? lastName.value : this.lastName,
    fullName: fullName.present ? fullName.value : this.fullName,
    email: email.present ? email.value : this.email,
    phone: phone.present ? phone.value : this.phone,
    streetAddress: streetAddress.present
        ? streetAddress.value
        : this.streetAddress,
    city: city.present ? city.value : this.city,
    stateRegion: stateRegion.present ? stateRegion.value : this.stateRegion,
    postalCode: postalCode.present ? postalCode.value : this.postalCode,
    country: country.present ? country.value : this.country,
    dateOfBirth: dateOfBirth.present ? dateOfBirth.value : this.dateOfBirth,
    gender: gender.present ? gender.value : this.gender,
    customFieldsJson: customFieldsJson.present
        ? customFieldsJson.value
        : this.customFieldsJson,
    autofillEnabled: autofillEnabled ?? this.autofillEnabled,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    reminderDismissedAt: reminderDismissedAt.present
        ? reminderDismissedAt.value
        : this.reminderDismissedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserProfileRow copyWithCompanion(UserProfileTableCompanion data) {
    return UserProfileRow(
      id: data.id.present ? data.id.value : this.id,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      middleName: data.middleName.present
          ? data.middleName.value
          : this.middleName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      email: data.email.present ? data.email.value : this.email,
      phone: data.phone.present ? data.phone.value : this.phone,
      streetAddress: data.streetAddress.present
          ? data.streetAddress.value
          : this.streetAddress,
      city: data.city.present ? data.city.value : this.city,
      stateRegion: data.stateRegion.present
          ? data.stateRegion.value
          : this.stateRegion,
      postalCode: data.postalCode.present
          ? data.postalCode.value
          : this.postalCode,
      country: data.country.present ? data.country.value : this.country,
      dateOfBirth: data.dateOfBirth.present
          ? data.dateOfBirth.value
          : this.dateOfBirth,
      gender: data.gender.present ? data.gender.value : this.gender,
      customFieldsJson: data.customFieldsJson.present
          ? data.customFieldsJson.value
          : this.customFieldsJson,
      autofillEnabled: data.autofillEnabled.present
          ? data.autofillEnabled.value
          : this.autofillEnabled,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
      reminderDismissedAt: data.reminderDismissedAt.present
          ? data.reminderDismissedAt.value
          : this.reminderDismissedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileRow(')
          ..write('id: $id, ')
          ..write('firstName: $firstName, ')
          ..write('middleName: $middleName, ')
          ..write('lastName: $lastName, ')
          ..write('fullName: $fullName, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('streetAddress: $streetAddress, ')
          ..write('city: $city, ')
          ..write('stateRegion: $stateRegion, ')
          ..write('postalCode: $postalCode, ')
          ..write('country: $country, ')
          ..write('dateOfBirth: $dateOfBirth, ')
          ..write('gender: $gender, ')
          ..write('customFieldsJson: $customFieldsJson, ')
          ..write('autofillEnabled: $autofillEnabled, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('reminderDismissedAt: $reminderDismissedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    firstName,
    middleName,
    lastName,
    fullName,
    email,
    phone,
    streetAddress,
    city,
    stateRegion,
    postalCode,
    country,
    dateOfBirth,
    gender,
    customFieldsJson,
    autofillEnabled,
    onboardingCompleted,
    reminderDismissedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfileRow &&
          other.id == this.id &&
          other.firstName == this.firstName &&
          other.middleName == this.middleName &&
          other.lastName == this.lastName &&
          other.fullName == this.fullName &&
          other.email == this.email &&
          other.phone == this.phone &&
          other.streetAddress == this.streetAddress &&
          other.city == this.city &&
          other.stateRegion == this.stateRegion &&
          other.postalCode == this.postalCode &&
          other.country == this.country &&
          other.dateOfBirth == this.dateOfBirth &&
          other.gender == this.gender &&
          other.customFieldsJson == this.customFieldsJson &&
          other.autofillEnabled == this.autofillEnabled &&
          other.onboardingCompleted == this.onboardingCompleted &&
          other.reminderDismissedAt == this.reminderDismissedAt &&
          other.updatedAt == this.updatedAt);
}

class UserProfileTableCompanion extends UpdateCompanion<UserProfileRow> {
  final Value<String> id;
  final Value<String?> firstName;
  final Value<String?> middleName;
  final Value<String?> lastName;
  final Value<String?> fullName;
  final Value<String?> email;
  final Value<String?> phone;
  final Value<String?> streetAddress;
  final Value<String?> city;
  final Value<String?> stateRegion;
  final Value<String?> postalCode;
  final Value<String?> country;
  final Value<String?> dateOfBirth;
  final Value<String?> gender;
  final Value<String?> customFieldsJson;
  final Value<bool> autofillEnabled;
  final Value<bool> onboardingCompleted;
  final Value<DateTime?> reminderDismissedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const UserProfileTableCompanion({
    this.id = const Value.absent(),
    this.firstName = const Value.absent(),
    this.middleName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.fullName = const Value.absent(),
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.streetAddress = const Value.absent(),
    this.city = const Value.absent(),
    this.stateRegion = const Value.absent(),
    this.postalCode = const Value.absent(),
    this.country = const Value.absent(),
    this.dateOfBirth = const Value.absent(),
    this.gender = const Value.absent(),
    this.customFieldsJson = const Value.absent(),
    this.autofillEnabled = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.reminderDismissedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserProfileTableCompanion.insert({
    required String id,
    this.firstName = const Value.absent(),
    this.middleName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.fullName = const Value.absent(),
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.streetAddress = const Value.absent(),
    this.city = const Value.absent(),
    this.stateRegion = const Value.absent(),
    this.postalCode = const Value.absent(),
    this.country = const Value.absent(),
    this.dateOfBirth = const Value.absent(),
    this.gender = const Value.absent(),
    this.customFieldsJson = const Value.absent(),
    this.autofillEnabled = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.reminderDismissedAt = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt);
  static Insertable<UserProfileRow> custom({
    Expression<String>? id,
    Expression<String>? firstName,
    Expression<String>? middleName,
    Expression<String>? lastName,
    Expression<String>? fullName,
    Expression<String>? email,
    Expression<String>? phone,
    Expression<String>? streetAddress,
    Expression<String>? city,
    Expression<String>? stateRegion,
    Expression<String>? postalCode,
    Expression<String>? country,
    Expression<String>? dateOfBirth,
    Expression<String>? gender,
    Expression<String>? customFieldsJson,
    Expression<bool>? autofillEnabled,
    Expression<bool>? onboardingCompleted,
    Expression<DateTime>? reminderDismissedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (firstName != null) 'first_name': firstName,
      if (middleName != null) 'middle_name': middleName,
      if (lastName != null) 'last_name': lastName,
      if (fullName != null) 'full_name': fullName,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
      if (streetAddress != null) 'street_address': streetAddress,
      if (city != null) 'city': city,
      if (stateRegion != null) 'state_region': stateRegion,
      if (postalCode != null) 'postal_code': postalCode,
      if (country != null) 'country': country,
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
      if (gender != null) 'gender': gender,
      if (customFieldsJson != null) 'custom_fields_json': customFieldsJson,
      if (autofillEnabled != null) 'autofill_enabled': autofillEnabled,
      if (onboardingCompleted != null)
        'onboarding_completed': onboardingCompleted,
      if (reminderDismissedAt != null)
        'reminder_dismissed_at': reminderDismissedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserProfileTableCompanion copyWith({
    Value<String>? id,
    Value<String?>? firstName,
    Value<String?>? middleName,
    Value<String?>? lastName,
    Value<String?>? fullName,
    Value<String?>? email,
    Value<String?>? phone,
    Value<String?>? streetAddress,
    Value<String?>? city,
    Value<String?>? stateRegion,
    Value<String?>? postalCode,
    Value<String?>? country,
    Value<String?>? dateOfBirth,
    Value<String?>? gender,
    Value<String?>? customFieldsJson,
    Value<bool>? autofillEnabled,
    Value<bool>? onboardingCompleted,
    Value<DateTime?>? reminderDismissedAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return UserProfileTableCompanion(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      streetAddress: streetAddress ?? this.streetAddress,
      city: city ?? this.city,
      stateRegion: stateRegion ?? this.stateRegion,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      customFieldsJson: customFieldsJson ?? this.customFieldsJson,
      autofillEnabled: autofillEnabled ?? this.autofillEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      reminderDismissedAt: reminderDismissedAt ?? this.reminderDismissedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (firstName.present) {
      map['first_name'] = Variable<String>(firstName.value);
    }
    if (middleName.present) {
      map['middle_name'] = Variable<String>(middleName.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (streetAddress.present) {
      map['street_address'] = Variable<String>(streetAddress.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (stateRegion.present) {
      map['state_region'] = Variable<String>(stateRegion.value);
    }
    if (postalCode.present) {
      map['postal_code'] = Variable<String>(postalCode.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (dateOfBirth.present) {
      map['date_of_birth'] = Variable<String>(dateOfBirth.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (customFieldsJson.present) {
      map['custom_fields_json'] = Variable<String>(customFieldsJson.value);
    }
    if (autofillEnabled.present) {
      map['autofill_enabled'] = Variable<bool>(autofillEnabled.value);
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    if (reminderDismissedAt.present) {
      map['reminder_dismissed_at'] = Variable<DateTime>(
        reminderDismissedAt.value,
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileTableCompanion(')
          ..write('id: $id, ')
          ..write('firstName: $firstName, ')
          ..write('middleName: $middleName, ')
          ..write('lastName: $lastName, ')
          ..write('fullName: $fullName, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('streetAddress: $streetAddress, ')
          ..write('city: $city, ')
          ..write('stateRegion: $stateRegion, ')
          ..write('postalCode: $postalCode, ')
          ..write('country: $country, ')
          ..write('dateOfBirth: $dateOfBirth, ')
          ..write('gender: $gender, ')
          ..write('customFieldsJson: $customFieldsJson, ')
          ..write('autofillEnabled: $autofillEnabled, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('reminderDismissedAt: $reminderDismissedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DocumentsTableTable documentsTable = $DocumentsTableTable(this);
  late final $RecipientsTableTable recipientsTable = $RecipientsTableTable(
    this,
  );
  late final $ShareHistoryTableTable shareHistoryTable =
      $ShareHistoryTableTable(this);
  late final $SavedSignaturesTableTable savedSignaturesTable =
      $SavedSignaturesTableTable(this);
  late final $UserProfileTableTable userProfileTable = $UserProfileTableTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    documentsTable,
    recipientsTable,
    shareHistoryTable,
    savedSignaturesTable,
    userProfileTable,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'documents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('share_history', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recipients',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('share_history', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$DocumentsTableTableCreateCompanionBuilder =
    DocumentsTableCompanion Function({
      required String id,
      required String title,
      required String originalFilePath,
      Value<String?> editedFilePath,
      Value<String?> exportedFilePath,
      Value<String?> thumbnailPath,
      Value<int> pageCount,
      Value<int> fileSizeBytes,
      Value<String> status,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> lastOpenedAt,
      Value<String?> annotationsJson,
      Value<String?> formSessionJson,
      Value<int> rowid,
    });
typedef $$DocumentsTableTableUpdateCompanionBuilder =
    DocumentsTableCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> originalFilePath,
      Value<String?> editedFilePath,
      Value<String?> exportedFilePath,
      Value<String?> thumbnailPath,
      Value<int> pageCount,
      Value<int> fileSizeBytes,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> lastOpenedAt,
      Value<String?> annotationsJson,
      Value<String?> formSessionJson,
      Value<int> rowid,
    });

final class $$DocumentsTableTableReferences
    extends BaseReferences<_$AppDatabase, $DocumentsTableTable, DocumentRow> {
  $$DocumentsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ShareHistoryTableTable, List<ShareHistoryRow>>
  _shareHistoryTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.shareHistoryTable,
        aliasName: 'documents__id__share_history__document_id',
      );

  $$ShareHistoryTableTableProcessedTableManager get shareHistoryTableRefs {
    final manager = $$ShareHistoryTableTableTableManager(
      $_db,
      $_db.shareHistoryTable,
    ).filter((f) => f.documentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _shareHistoryTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DocumentsTableTableFilterComposer
    extends Composer<_$AppDatabase, $DocumentsTableTable> {
  $$DocumentsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalFilePath => $composableBuilder(
    column: $table.originalFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editedFilePath => $composableBuilder(
    column: $table.editedFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exportedFilePath => $composableBuilder(
    column: $table.exportedFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get annotationsJson => $composableBuilder(
    column: $table.annotationsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formSessionJson => $composableBuilder(
    column: $table.formSessionJson,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> shareHistoryTableRefs(
    Expression<bool> Function($$ShareHistoryTableTableFilterComposer f) f,
  ) {
    final $$ShareHistoryTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shareHistoryTable,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShareHistoryTableTableFilterComposer(
            $db: $db,
            $table: $db.shareHistoryTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocumentsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DocumentsTableTable> {
  $$DocumentsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalFilePath => $composableBuilder(
    column: $table.originalFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editedFilePath => $composableBuilder(
    column: $table.editedFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exportedFilePath => $composableBuilder(
    column: $table.exportedFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get annotationsJson => $composableBuilder(
    column: $table.annotationsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formSessionJson => $composableBuilder(
    column: $table.formSessionJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DocumentsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DocumentsTableTable> {
  $$DocumentsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get originalFilePath => $composableBuilder(
    column: $table.originalFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get editedFilePath => $composableBuilder(
    column: $table.editedFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exportedFilePath => $composableBuilder(
    column: $table.exportedFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pageCount =>
      $composableBuilder(column: $table.pageCount, builder: (column) => column);

  GeneratedColumn<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get annotationsJson => $composableBuilder(
    column: $table.annotationsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get formSessionJson => $composableBuilder(
    column: $table.formSessionJson,
    builder: (column) => column,
  );

  Expression<T> shareHistoryTableRefs<T extends Object>(
    Expression<T> Function($$ShareHistoryTableTableAnnotationComposer a) f,
  ) {
    final $$ShareHistoryTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.shareHistoryTable,
          getReferencedColumn: (t) => t.documentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ShareHistoryTableTableAnnotationComposer(
                $db: $db,
                $table: $db.shareHistoryTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$DocumentsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DocumentsTableTable,
          DocumentRow,
          $$DocumentsTableTableFilterComposer,
          $$DocumentsTableTableOrderingComposer,
          $$DocumentsTableTableAnnotationComposer,
          $$DocumentsTableTableCreateCompanionBuilder,
          $$DocumentsTableTableUpdateCompanionBuilder,
          (DocumentRow, $$DocumentsTableTableReferences),
          DocumentRow,
          PrefetchHooks Function({bool shareHistoryTableRefs})
        > {
  $$DocumentsTableTableTableManager(
    _$AppDatabase db,
    $DocumentsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> originalFilePath = const Value.absent(),
                Value<String?> editedFilePath = const Value.absent(),
                Value<String?> exportedFilePath = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<int> pageCount = const Value.absent(),
                Value<int> fileSizeBytes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> lastOpenedAt = const Value.absent(),
                Value<String?> annotationsJson = const Value.absent(),
                Value<String?> formSessionJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentsTableCompanion(
                id: id,
                title: title,
                originalFilePath: originalFilePath,
                editedFilePath: editedFilePath,
                exportedFilePath: exportedFilePath,
                thumbnailPath: thumbnailPath,
                pageCount: pageCount,
                fileSizeBytes: fileSizeBytes,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
                lastOpenedAt: lastOpenedAt,
                annotationsJson: annotationsJson,
                formSessionJson: formSessionJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String originalFilePath,
                Value<String?> editedFilePath = const Value.absent(),
                Value<String?> exportedFilePath = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<int> pageCount = const Value.absent(),
                Value<int> fileSizeBytes = const Value.absent(),
                Value<String> status = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> lastOpenedAt = const Value.absent(),
                Value<String?> annotationsJson = const Value.absent(),
                Value<String?> formSessionJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentsTableCompanion.insert(
                id: id,
                title: title,
                originalFilePath: originalFilePath,
                editedFilePath: editedFilePath,
                exportedFilePath: exportedFilePath,
                thumbnailPath: thumbnailPath,
                pageCount: pageCount,
                fileSizeBytes: fileSizeBytes,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
                lastOpenedAt: lastOpenedAt,
                annotationsJson: annotationsJson,
                formSessionJson: formSessionJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DocumentsTableTable, DocumentRow>(table),
                  $$DocumentsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({shareHistoryTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (shareHistoryTableRefs) db.shareHistoryTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (shareHistoryTableRefs)
                    await $_getPrefetchedDataByColumns<
                      DocumentRow,
                      $DocumentsTableTable,
                      ShareHistoryRow,
                      $ShareHistoryTableTable
                    >(
                      currentTable: table,
                      referencedTable: $$DocumentsTableTableReferences
                          ._shareHistoryTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$DocumentsTableTableReferences(
                            db,
                            table,
                            p0,
                          ).shareHistoryTableRefs,
                      currentColumn: 'id',
                      referencedColumn: 'document_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DocumentsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DocumentsTableTable,
      DocumentRow,
      $$DocumentsTableTableFilterComposer,
      $$DocumentsTableTableOrderingComposer,
      $$DocumentsTableTableAnnotationComposer,
      $$DocumentsTableTableCreateCompanionBuilder,
      $$DocumentsTableTableUpdateCompanionBuilder,
      (DocumentRow, $$DocumentsTableTableReferences),
      DocumentRow,
      PrefetchHooks Function({bool shareHistoryTableRefs})
    >;
typedef $$RecipientsTableTableCreateCompanionBuilder =
    RecipientsTableCompanion Function({
      required String id,
      required String displayName,
      required String channel,
      required String contactValue,
      Value<String?> email,
      Value<String?> phone,
      Value<String?> preferredEmailApp,
      Value<String?> notes,
      Value<bool> isFavorite,
      Value<int> shareCount,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> lastSharedAt,
      Value<int> rowid,
    });
typedef $$RecipientsTableTableUpdateCompanionBuilder =
    RecipientsTableCompanion Function({
      Value<String> id,
      Value<String> displayName,
      Value<String> channel,
      Value<String> contactValue,
      Value<String?> email,
      Value<String?> phone,
      Value<String?> preferredEmailApp,
      Value<String?> notes,
      Value<bool> isFavorite,
      Value<int> shareCount,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> lastSharedAt,
      Value<int> rowid,
    });

final class $$RecipientsTableTableReferences
    extends BaseReferences<_$AppDatabase, $RecipientsTableTable, RecipientRow> {
  $$RecipientsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ShareHistoryTableTable, List<ShareHistoryRow>>
  _shareHistoryTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.shareHistoryTable,
        aliasName: 'recipients__id__share_history__recipient_id',
      );

  $$ShareHistoryTableTableProcessedTableManager get shareHistoryTableRefs {
    final manager = $$ShareHistoryTableTableTableManager(
      $_db,
      $_db.shareHistoryTable,
    ).filter((f) => f.recipientId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _shareHistoryTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RecipientsTableTableFilterComposer
    extends Composer<_$AppDatabase, $RecipientsTableTable> {
  $$RecipientsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contactValue => $composableBuilder(
    column: $table.contactValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredEmailApp => $composableBuilder(
    column: $table.preferredEmailApp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shareCount => $composableBuilder(
    column: $table.shareCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSharedAt => $composableBuilder(
    column: $table.lastSharedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> shareHistoryTableRefs(
    Expression<bool> Function($$ShareHistoryTableTableFilterComposer f) f,
  ) {
    final $$ShareHistoryTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shareHistoryTable,
      getReferencedColumn: (t) => t.recipientId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShareHistoryTableTableFilterComposer(
            $db: $db,
            $table: $db.shareHistoryTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecipientsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $RecipientsTableTable> {
  $$RecipientsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contactValue => $composableBuilder(
    column: $table.contactValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredEmailApp => $composableBuilder(
    column: $table.preferredEmailApp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shareCount => $composableBuilder(
    column: $table.shareCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSharedAt => $composableBuilder(
    column: $table.lastSharedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecipientsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecipientsTableTable> {
  $$RecipientsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<String> get contactValue => $composableBuilder(
    column: $table.contactValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get preferredEmailApp => $composableBuilder(
    column: $table.preferredEmailApp,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<int> get shareCount => $composableBuilder(
    column: $table.shareCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSharedAt => $composableBuilder(
    column: $table.lastSharedAt,
    builder: (column) => column,
  );

  Expression<T> shareHistoryTableRefs<T extends Object>(
    Expression<T> Function($$ShareHistoryTableTableAnnotationComposer a) f,
  ) {
    final $$ShareHistoryTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.shareHistoryTable,
          getReferencedColumn: (t) => t.recipientId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ShareHistoryTableTableAnnotationComposer(
                $db: $db,
                $table: $db.shareHistoryTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$RecipientsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecipientsTableTable,
          RecipientRow,
          $$RecipientsTableTableFilterComposer,
          $$RecipientsTableTableOrderingComposer,
          $$RecipientsTableTableAnnotationComposer,
          $$RecipientsTableTableCreateCompanionBuilder,
          $$RecipientsTableTableUpdateCompanionBuilder,
          (RecipientRow, $$RecipientsTableTableReferences),
          RecipientRow,
          PrefetchHooks Function({bool shareHistoryTableRefs})
        > {
  $$RecipientsTableTableTableManager(
    _$AppDatabase db,
    $RecipientsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipientsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipientsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipientsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> channel = const Value.absent(),
                Value<String> contactValue = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> preferredEmailApp = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> shareCount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> lastSharedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecipientsTableCompanion(
                id: id,
                displayName: displayName,
                channel: channel,
                contactValue: contactValue,
                email: email,
                phone: phone,
                preferredEmailApp: preferredEmailApp,
                notes: notes,
                isFavorite: isFavorite,
                shareCount: shareCount,
                createdAt: createdAt,
                updatedAt: updatedAt,
                lastSharedAt: lastSharedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String displayName,
                required String channel,
                required String contactValue,
                Value<String?> email = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> preferredEmailApp = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> shareCount = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> lastSharedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecipientsTableCompanion.insert(
                id: id,
                displayName: displayName,
                channel: channel,
                contactValue: contactValue,
                email: email,
                phone: phone,
                preferredEmailApp: preferredEmailApp,
                notes: notes,
                isFavorite: isFavorite,
                shareCount: shareCount,
                createdAt: createdAt,
                updatedAt: updatedAt,
                lastSharedAt: lastSharedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecipientsTableTable, RecipientRow>(table),
                  $$RecipientsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({shareHistoryTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (shareHistoryTableRefs) db.shareHistoryTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (shareHistoryTableRefs)
                    await $_getPrefetchedDataByColumns<
                      RecipientRow,
                      $RecipientsTableTable,
                      ShareHistoryRow,
                      $ShareHistoryTableTable
                    >(
                      currentTable: table,
                      referencedTable: $$RecipientsTableTableReferences
                          ._shareHistoryTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$RecipientsTableTableReferences(
                            db,
                            table,
                            p0,
                          ).shareHistoryTableRefs,
                      currentColumn: 'id',
                      referencedColumn: 'recipient_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RecipientsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecipientsTableTable,
      RecipientRow,
      $$RecipientsTableTableFilterComposer,
      $$RecipientsTableTableOrderingComposer,
      $$RecipientsTableTableAnnotationComposer,
      $$RecipientsTableTableCreateCompanionBuilder,
      $$RecipientsTableTableUpdateCompanionBuilder,
      (RecipientRow, $$RecipientsTableTableReferences),
      RecipientRow,
      PrefetchHooks Function({bool shareHistoryTableRefs})
    >;
typedef $$ShareHistoryTableTableCreateCompanionBuilder =
    ShareHistoryTableCompanion Function({
      required String id,
      required String documentId,
      Value<String?> recipientId,
      required String channel,
      required String recipientSnapshot,
      Value<String> documentTitleSnapshot,
      Value<String> documentVersion,
      Value<String> status,
      required String sharedFilePath,
      required DateTime sharedAt,
      Value<DateTime?> confirmedAt,
      Value<int> rowid,
    });
typedef $$ShareHistoryTableTableUpdateCompanionBuilder =
    ShareHistoryTableCompanion Function({
      Value<String> id,
      Value<String> documentId,
      Value<String?> recipientId,
      Value<String> channel,
      Value<String> recipientSnapshot,
      Value<String> documentTitleSnapshot,
      Value<String> documentVersion,
      Value<String> status,
      Value<String> sharedFilePath,
      Value<DateTime> sharedAt,
      Value<DateTime?> confirmedAt,
      Value<int> rowid,
    });

final class $$ShareHistoryTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ShareHistoryTableTable,
          ShareHistoryRow
        > {
  $$ShareHistoryTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DocumentsTableTable _documentIdTable(_$AppDatabase db) => db
      .documentsTable
      .createAlias('share_history__document_id__documents__id');

  $$DocumentsTableTableProcessedTableManager get documentId {
    final $_column = $_itemColumn<String>('document_id')!;

    final manager = $$DocumentsTableTableTableManager(
      $_db,
      $_db.documentsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_documentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RecipientsTableTable _recipientIdTable(_$AppDatabase db) => db
      .recipientsTable
      .createAlias('share_history__recipient_id__recipients__id');

  $$RecipientsTableTableProcessedTableManager? get recipientId {
    final $_column = $_itemColumn<String>('recipient_id');
    if ($_column == null) return null;
    final manager = $$RecipientsTableTableTableManager(
      $_db,
      $_db.recipientsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recipientIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ShareHistoryTableTableFilterComposer
    extends Composer<_$AppDatabase, $ShareHistoryTableTable> {
  $$ShareHistoryTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipientSnapshot => $composableBuilder(
    column: $table.recipientSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get documentTitleSnapshot => $composableBuilder(
    column: $table.documentTitleSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get documentVersion => $composableBuilder(
    column: $table.documentVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sharedFilePath => $composableBuilder(
    column: $table.sharedFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sharedAt => $composableBuilder(
    column: $table.sharedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get confirmedAt => $composableBuilder(
    column: $table.confirmedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DocumentsTableTableFilterComposer get documentId {
    final $$DocumentsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableTableFilterComposer(
            $db: $db,
            $table: $db.documentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecipientsTableTableFilterComposer get recipientId {
    final $$RecipientsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipientId,
      referencedTable: $db.recipientsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipientsTableTableFilterComposer(
            $db: $db,
            $table: $db.recipientsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShareHistoryTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ShareHistoryTableTable> {
  $$ShareHistoryTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipientSnapshot => $composableBuilder(
    column: $table.recipientSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get documentTitleSnapshot => $composableBuilder(
    column: $table.documentTitleSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get documentVersion => $composableBuilder(
    column: $table.documentVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sharedFilePath => $composableBuilder(
    column: $table.sharedFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sharedAt => $composableBuilder(
    column: $table.sharedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get confirmedAt => $composableBuilder(
    column: $table.confirmedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DocumentsTableTableOrderingComposer get documentId {
    final $$DocumentsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableTableOrderingComposer(
            $db: $db,
            $table: $db.documentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecipientsTableTableOrderingComposer get recipientId {
    final $$RecipientsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipientId,
      referencedTable: $db.recipientsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipientsTableTableOrderingComposer(
            $db: $db,
            $table: $db.recipientsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShareHistoryTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShareHistoryTableTable> {
  $$ShareHistoryTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<String> get recipientSnapshot => $composableBuilder(
    column: $table.recipientSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get documentTitleSnapshot => $composableBuilder(
    column: $table.documentTitleSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get documentVersion => $composableBuilder(
    column: $table.documentVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get sharedFilePath => $composableBuilder(
    column: $table.sharedFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get sharedAt =>
      $composableBuilder(column: $table.sharedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get confirmedAt => $composableBuilder(
    column: $table.confirmedAt,
    builder: (column) => column,
  );

  $$DocumentsTableTableAnnotationComposer get documentId {
    final $$DocumentsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.documentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecipientsTableTableAnnotationComposer get recipientId {
    final $$RecipientsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipientId,
      referencedTable: $db.recipientsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipientsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.recipientsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShareHistoryTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShareHistoryTableTable,
          ShareHistoryRow,
          $$ShareHistoryTableTableFilterComposer,
          $$ShareHistoryTableTableOrderingComposer,
          $$ShareHistoryTableTableAnnotationComposer,
          $$ShareHistoryTableTableCreateCompanionBuilder,
          $$ShareHistoryTableTableUpdateCompanionBuilder,
          (ShareHistoryRow, $$ShareHistoryTableTableReferences),
          ShareHistoryRow,
          PrefetchHooks Function({bool documentId, bool recipientId})
        > {
  $$ShareHistoryTableTableTableManager(
    _$AppDatabase db,
    $ShareHistoryTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShareHistoryTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShareHistoryTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShareHistoryTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> documentId = const Value.absent(),
                Value<String?> recipientId = const Value.absent(),
                Value<String> channel = const Value.absent(),
                Value<String> recipientSnapshot = const Value.absent(),
                Value<String> documentTitleSnapshot = const Value.absent(),
                Value<String> documentVersion = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> sharedFilePath = const Value.absent(),
                Value<DateTime> sharedAt = const Value.absent(),
                Value<DateTime?> confirmedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShareHistoryTableCompanion(
                id: id,
                documentId: documentId,
                recipientId: recipientId,
                channel: channel,
                recipientSnapshot: recipientSnapshot,
                documentTitleSnapshot: documentTitleSnapshot,
                documentVersion: documentVersion,
                status: status,
                sharedFilePath: sharedFilePath,
                sharedAt: sharedAt,
                confirmedAt: confirmedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String documentId,
                Value<String?> recipientId = const Value.absent(),
                required String channel,
                required String recipientSnapshot,
                Value<String> documentTitleSnapshot = const Value.absent(),
                Value<String> documentVersion = const Value.absent(),
                Value<String> status = const Value.absent(),
                required String sharedFilePath,
                required DateTime sharedAt,
                Value<DateTime?> confirmedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShareHistoryTableCompanion.insert(
                id: id,
                documentId: documentId,
                recipientId: recipientId,
                channel: channel,
                recipientSnapshot: recipientSnapshot,
                documentTitleSnapshot: documentTitleSnapshot,
                documentVersion: documentVersion,
                status: status,
                sharedFilePath: sharedFilePath,
                sharedAt: sharedAt,
                confirmedAt: confirmedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShareHistoryTableTable, ShareHistoryRow>(table),
                  $$ShareHistoryTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({documentId = false, recipientId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (documentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.documentId,
                        referencedTable: $$ShareHistoryTableTableReferences
                            ._documentIdTable(db),
                        referencedColumn: $$ShareHistoryTableTableReferences
                            ._documentIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (recipientId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.recipientId,
                        referencedTable: $$ShareHistoryTableTableReferences
                            ._recipientIdTable(db),
                        referencedColumn: $$ShareHistoryTableTableReferences
                            ._recipientIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ShareHistoryTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShareHistoryTableTable,
      ShareHistoryRow,
      $$ShareHistoryTableTableFilterComposer,
      $$ShareHistoryTableTableOrderingComposer,
      $$ShareHistoryTableTableAnnotationComposer,
      $$ShareHistoryTableTableCreateCompanionBuilder,
      $$ShareHistoryTableTableUpdateCompanionBuilder,
      (ShareHistoryRow, $$ShareHistoryTableTableReferences),
      ShareHistoryRow,
      PrefetchHooks Function({bool documentId, bool recipientId})
    >;
typedef $$SavedSignaturesTableTableCreateCompanionBuilder =
    SavedSignaturesTableCompanion Function({
      required String id,
      required String label,
      required String imagePath,
      Value<bool> isDefault,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$SavedSignaturesTableTableUpdateCompanionBuilder =
    SavedSignaturesTableCompanion Function({
      Value<String> id,
      Value<String> label,
      Value<String> imagePath,
      Value<bool> isDefault,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$SavedSignaturesTableTableFilterComposer
    extends Composer<_$AppDatabase, $SavedSignaturesTableTable> {
  $$SavedSignaturesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedSignaturesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedSignaturesTableTable> {
  $$SavedSignaturesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedSignaturesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedSignaturesTableTable> {
  $$SavedSignaturesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SavedSignaturesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedSignaturesTableTable,
          SavedSignatureRow,
          $$SavedSignaturesTableTableFilterComposer,
          $$SavedSignaturesTableTableOrderingComposer,
          $$SavedSignaturesTableTableAnnotationComposer,
          $$SavedSignaturesTableTableCreateCompanionBuilder,
          $$SavedSignaturesTableTableUpdateCompanionBuilder,
          (
            SavedSignatureRow,
            BaseReferences<
              _$AppDatabase,
              $SavedSignaturesTableTable,
              SavedSignatureRow
            >,
          ),
          SavedSignatureRow,
          PrefetchHooks Function()
        > {
  $$SavedSignaturesTableTableTableManager(
    _$AppDatabase db,
    $SavedSignaturesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedSignaturesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedSignaturesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SavedSignaturesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> imagePath = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedSignaturesTableCompanion(
                id: id,
                label: label,
                imagePath: imagePath,
                isDefault: isDefault,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String label,
                required String imagePath,
                Value<bool> isDefault = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SavedSignaturesTableCompanion.insert(
                id: id,
                label: label,
                imagePath: imagePath,
                isDefault: isDefault,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedSignaturesTableTable, SavedSignatureRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SavedSignaturesTableTable,
                    SavedSignatureRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedSignaturesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedSignaturesTableTable,
      SavedSignatureRow,
      $$SavedSignaturesTableTableFilterComposer,
      $$SavedSignaturesTableTableOrderingComposer,
      $$SavedSignaturesTableTableAnnotationComposer,
      $$SavedSignaturesTableTableCreateCompanionBuilder,
      $$SavedSignaturesTableTableUpdateCompanionBuilder,
      (
        SavedSignatureRow,
        BaseReferences<
          _$AppDatabase,
          $SavedSignaturesTableTable,
          SavedSignatureRow
        >,
      ),
      SavedSignatureRow,
      PrefetchHooks Function()
    >;
typedef $$UserProfileTableTableCreateCompanionBuilder =
    UserProfileTableCompanion Function({
      required String id,
      Value<String?> firstName,
      Value<String?> middleName,
      Value<String?> lastName,
      Value<String?> fullName,
      Value<String?> email,
      Value<String?> phone,
      Value<String?> streetAddress,
      Value<String?> city,
      Value<String?> stateRegion,
      Value<String?> postalCode,
      Value<String?> country,
      Value<String?> dateOfBirth,
      Value<String?> gender,
      Value<String?> customFieldsJson,
      Value<bool> autofillEnabled,
      Value<bool> onboardingCompleted,
      Value<DateTime?> reminderDismissedAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$UserProfileTableTableUpdateCompanionBuilder =
    UserProfileTableCompanion Function({
      Value<String> id,
      Value<String?> firstName,
      Value<String?> middleName,
      Value<String?> lastName,
      Value<String?> fullName,
      Value<String?> email,
      Value<String?> phone,
      Value<String?> streetAddress,
      Value<String?> city,
      Value<String?> stateRegion,
      Value<String?> postalCode,
      Value<String?> country,
      Value<String?> dateOfBirth,
      Value<String?> gender,
      Value<String?> customFieldsJson,
      Value<bool> autofillEnabled,
      Value<bool> onboardingCompleted,
      Value<DateTime?> reminderDismissedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$UserProfileTableTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfileTableTable> {
  $$UserProfileTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get middleName => $composableBuilder(
    column: $table.middleName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get streetAddress => $composableBuilder(
    column: $table.streetAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stateRegion => $composableBuilder(
    column: $table.stateRegion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get postalCode => $composableBuilder(
    column: $table.postalCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customFieldsJson => $composableBuilder(
    column: $table.customFieldsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autofillEnabled => $composableBuilder(
    column: $table.autofillEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reminderDismissedAt => $composableBuilder(
    column: $table.reminderDismissedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserProfileTableTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfileTableTable> {
  $$UserProfileTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get middleName => $composableBuilder(
    column: $table.middleName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get streetAddress => $composableBuilder(
    column: $table.streetAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateRegion => $composableBuilder(
    column: $table.stateRegion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get postalCode => $composableBuilder(
    column: $table.postalCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customFieldsJson => $composableBuilder(
    column: $table.customFieldsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autofillEnabled => $composableBuilder(
    column: $table.autofillEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reminderDismissedAt => $composableBuilder(
    column: $table.reminderDismissedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserProfileTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfileTableTable> {
  $$UserProfileTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => column);

  GeneratedColumn<String> get middleName => $composableBuilder(
    column: $table.middleName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => column);

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get streetAddress => $composableBuilder(
    column: $table.streetAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get stateRegion => $composableBuilder(
    column: $table.stateRegion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get postalCode => $composableBuilder(
    column: $table.postalCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<String> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<String> get customFieldsJson => $composableBuilder(
    column: $table.customFieldsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autofillEnabled => $composableBuilder(
    column: $table.autofillEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get reminderDismissedAt => $composableBuilder(
    column: $table.reminderDismissedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserProfileTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserProfileTableTable,
          UserProfileRow,
          $$UserProfileTableTableFilterComposer,
          $$UserProfileTableTableOrderingComposer,
          $$UserProfileTableTableAnnotationComposer,
          $$UserProfileTableTableCreateCompanionBuilder,
          $$UserProfileTableTableUpdateCompanionBuilder,
          (
            UserProfileRow,
            BaseReferences<
              _$AppDatabase,
              $UserProfileTableTable,
              UserProfileRow
            >,
          ),
          UserProfileRow,
          PrefetchHooks Function()
        > {
  $$UserProfileTableTableTableManager(
    _$AppDatabase db,
    $UserProfileTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfileTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfileTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfileTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> firstName = const Value.absent(),
                Value<String?> middleName = const Value.absent(),
                Value<String?> lastName = const Value.absent(),
                Value<String?> fullName = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> streetAddress = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<String?> stateRegion = const Value.absent(),
                Value<String?> postalCode = const Value.absent(),
                Value<String?> country = const Value.absent(),
                Value<String?> dateOfBirth = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<String?> customFieldsJson = const Value.absent(),
                Value<bool> autofillEnabled = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<DateTime?> reminderDismissedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProfileTableCompanion(
                id: id,
                firstName: firstName,
                middleName: middleName,
                lastName: lastName,
                fullName: fullName,
                email: email,
                phone: phone,
                streetAddress: streetAddress,
                city: city,
                stateRegion: stateRegion,
                postalCode: postalCode,
                country: country,
                dateOfBirth: dateOfBirth,
                gender: gender,
                customFieldsJson: customFieldsJson,
                autofillEnabled: autofillEnabled,
                onboardingCompleted: onboardingCompleted,
                reminderDismissedAt: reminderDismissedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> firstName = const Value.absent(),
                Value<String?> middleName = const Value.absent(),
                Value<String?> lastName = const Value.absent(),
                Value<String?> fullName = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> streetAddress = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<String?> stateRegion = const Value.absent(),
                Value<String?> postalCode = const Value.absent(),
                Value<String?> country = const Value.absent(),
                Value<String?> dateOfBirth = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<String?> customFieldsJson = const Value.absent(),
                Value<bool> autofillEnabled = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<DateTime?> reminderDismissedAt = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => UserProfileTableCompanion.insert(
                id: id,
                firstName: firstName,
                middleName: middleName,
                lastName: lastName,
                fullName: fullName,
                email: email,
                phone: phone,
                streetAddress: streetAddress,
                city: city,
                stateRegion: stateRegion,
                postalCode: postalCode,
                country: country,
                dateOfBirth: dateOfBirth,
                gender: gender,
                customFieldsJson: customFieldsJson,
                autofillEnabled: autofillEnabled,
                onboardingCompleted: onboardingCompleted,
                reminderDismissedAt: reminderDismissedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserProfileTableTable, UserProfileRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UserProfileTableTable,
                    UserProfileRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserProfileTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserProfileTableTable,
      UserProfileRow,
      $$UserProfileTableTableFilterComposer,
      $$UserProfileTableTableOrderingComposer,
      $$UserProfileTableTableAnnotationComposer,
      $$UserProfileTableTableCreateCompanionBuilder,
      $$UserProfileTableTableUpdateCompanionBuilder,
      (
        UserProfileRow,
        BaseReferences<_$AppDatabase, $UserProfileTableTable, UserProfileRow>,
      ),
      UserProfileRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DocumentsTableTableTableManager get documentsTable =>
      $$DocumentsTableTableTableManager(_db, _db.documentsTable);
  $$RecipientsTableTableTableManager get recipientsTable =>
      $$RecipientsTableTableTableManager(_db, _db.recipientsTable);
  $$ShareHistoryTableTableTableManager get shareHistoryTable =>
      $$ShareHistoryTableTableTableManager(_db, _db.shareHistoryTable);
  $$SavedSignaturesTableTableTableManager get savedSignaturesTable =>
      $$SavedSignaturesTableTableTableManager(_db, _db.savedSignaturesTable);
  $$UserProfileTableTableTableManager get userProfileTable =>
      $$UserProfileTableTableTableManager(_db, _db.userProfileTable);
}
