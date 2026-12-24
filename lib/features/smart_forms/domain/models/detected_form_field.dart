import 'dart:convert';
import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../../pdf_editor/domain/models/editor_element.dart';

/// Semantic type of a detected PDF form field.
enum FormFieldType {
  text('Text'),
  date('Date'),
  checkbox('Checkbox'),
  radio('Radio option'),
  signature('Signature');

  const FormFieldType(this.label);

  final String label;

  static FormFieldType fromName(String? name) {
    return FormFieldType.values.firstWhere(
      (t) => t.name == name,
      orElse: () => FormFieldType.text,
    );
  }
}

/// Which detection engine produced a field candidate.
enum FormDetectionSource {
  acroForm,
  digitalLayout,
  ocrLayout;

  static FormDetectionSource fromName(String? name) {
    return FormDetectionSource.values.firstWhere(
      (s) => s.name == name,
      orElse: () => FormDetectionSource.acroForm,
    );
  }
}

/// Confidence level assigned by the detector.
enum FormFieldConfidence {
  high,
  medium;

  static FormFieldConfidence fromName(String? name) {
    return FormFieldConfidence.values.firstWhere(
      (c) => c.name == name,
      orElse: () => FormFieldConfidence.high,
    );
  }
}

/// Derived completion status of a detected field.
enum FormFieldStatus {
  pending('Pending'),
  completed('Completed'),
  skipped('Skipped');

  const FormFieldStatus(this.label);

  final String label;
}

/// A single fillable form field discovered inside a PDF document.
///
/// Coordinates ([x], [y], [width], [height]) are stored in **displayed PDF
/// points** (top-left origin), matching [EditorElement].
@immutable
class DetectedFormField {
  const DetectedFormField({
    required this.id,
    required this.pageIndex,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.type,
    required this.label,
    this.rawFieldName,
    this.groupId,
    this.optionLabel,
    this.choices = const [],
    this.initialValue,
    this.initiallyChecked = false,
    this.source = FormDetectionSource.acroForm,
    this.confidence = FormFieldConfidence.high,
    this.linkedElementId,
    this.isSkipped = false,
    this.isMultiline = false,
    this.isRequired = false,
  });

  final String id;
  final int pageIndex;
  final double x;
  final double y;
  final double width;
  final double height;
  final FormFieldType type;
  final String label;
  final String? rawFieldName;
  final String? groupId;
  final String? optionLabel;

  /// Optional preset values for combo/list AcroForm fields.
  final List<String> choices;

  final String? initialValue;
  final bool initiallyChecked;
  final FormDetectionSource source;
  final FormFieldConfidence confidence;

  /// ID of the [EditorElement] that currently holds this field's filled value.
  final String? linkedElementId;

  /// Explicit user skip flag. Derived status still prioritizes [completed] if
  /// a linked non-empty element exists.
  final bool isSkipped;

  final bool isMultiline;
  final bool isRequired;

  Rect get displayRect => Rect.fromLTWH(x, y, width, height);

  /// Single-source-of-truth status derived from [elements].
  FormFieldStatus resolveStatus(List<EditorElement> elements) {
    final linked = findLinkedElement(elements);
    if (linked != null && _hasContent(linked)) {
      return FormFieldStatus.completed;
    }
    if (isSkipped) {
      return FormFieldStatus.skipped;
    }
    return FormFieldStatus.pending;
  }

  /// Looks up the linked [EditorElement] inside [elements], if present.
  EditorElement? findLinkedElement(List<EditorElement> elements) {
    final targetId = linkedElementId;
    if (targetId == null) {
      return null;
    }
    for (final element in elements) {
      if (element.id == targetId) {
        return element;
      }
    }
    return null;
  }

  bool _hasContent(EditorElement element) {
    return switch (element.type) {
      EditorElementType.text ||
      EditorElementType.date =>
        (element.text ?? '').trim().isNotEmpty,
      EditorElementType.checkmark || EditorElementType.radioMark => true,
      EditorElementType.drawnSignature ||
      EditorElementType.importedSignature =>
        (element.imagePath ?? '').trim().isNotEmpty,
    };
  }

  DetectedFormField copyWith({
    String? id,
    int? pageIndex,
    double? x,
    double? y,
    double? width,
    double? height,
    FormFieldType? type,
    String? label,
    String? rawFieldName,
    String? groupId,
    String? optionLabel,
    List<String>? choices,
    String? initialValue,
    bool? initiallyChecked,
    FormDetectionSource? source,
    FormFieldConfidence? confidence,
    String? linkedElementId,
    bool clearLinkedElement = false,
    bool? isSkipped,
    bool? isMultiline,
    bool? isRequired,
  }) {
    return DetectedFormField(
      id: id ?? this.id,
      pageIndex: pageIndex ?? this.pageIndex,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      type: type ?? this.type,
      label: label ?? this.label,
      rawFieldName: rawFieldName ?? this.rawFieldName,
      groupId: groupId ?? this.groupId,
      optionLabel: optionLabel ?? this.optionLabel,
      choices: choices ?? this.choices,
      initialValue: initialValue ?? this.initialValue,
      initiallyChecked: initiallyChecked ?? this.initiallyChecked,
      source: source ?? this.source,
      confidence: confidence ?? this.confidence,
      linkedElementId:
          clearLinkedElement ? null : (linkedElementId ?? this.linkedElementId),
      isSkipped: isSkipped ?? this.isSkipped,
      isMultiline: isMultiline ?? this.isMultiline,
      isRequired: isRequired ?? this.isRequired,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'pageIndex': pageIndex,
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'type': type.name,
        'label': label,
        'rawFieldName': rawFieldName,
        'groupId': groupId,
        'optionLabel': optionLabel,
        'choices': choices,
        'initialValue': initialValue,
        'initiallyChecked': initiallyChecked,
        'source': source.name,
        'confidence': confidence.name,
        'linkedElementId': linkedElementId,
        'isSkipped': isSkipped,
        'isMultiline': isMultiline,
        'isRequired': isRequired,
      };

  factory DetectedFormField.fromJson(Map<String, Object?> json) {
    final rawChoices = json['choices'];
    return DetectedFormField(
      id: json['id'] as String,
      pageIndex: (json['pageIndex'] as num).toInt(),
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      type: FormFieldType.fromName(json['type'] as String?),
      label: json['label'] as String? ?? 'Field',
      rawFieldName: json['rawFieldName'] as String?,
      groupId: json['groupId'] as String?,
      optionLabel: json['optionLabel'] as String?,
      choices: rawChoices is List
          ? [for (final item in rawChoices) item.toString()]
          : const [],
      initialValue: json['initialValue'] as String?,
      initiallyChecked: json['initiallyChecked'] as bool? ?? false,
      source: FormDetectionSource.fromName(json['source'] as String?),
      confidence: FormFieldConfidence.fromName(json['confidence'] as String?),
      linkedElementId: json['linkedElementId'] as String?,
      isSkipped: json['isSkipped'] as bool? ?? false,
      isMultiline: json['isMultiline'] as bool? ?? false,
      isRequired: json['isRequired'] as bool? ?? false,
    );
  }
}

/// Persisted and live state for a document's smart-form filling session.
@immutable
class FormSessionState {
  const FormSessionState({
    this.fields = const [],
    this.activeFieldId,
    this.isGuidedMode = false,
    this.isScanning = false,
    this.hasScanned = false,
    this.scanError,
    this.lastScannedAt,
  });

  final List<DetectedFormField> fields;
  final String? activeFieldId;
  final bool isGuidedMode;
  final bool isScanning;
  final bool hasScanned;
  final String? scanError;
  final DateTime? lastScannedAt;

  bool get hasFields => fields.isNotEmpty;

  bool get hasAcroFormFields =>
      fields.any((f) => f.source == FormDetectionSource.acroForm);

  DetectedFormField? get activeField {
    final targetId = activeFieldId;
    if (targetId == null) {
      return null;
    }
    for (final field in fields) {
      if (field.id == targetId) {
        return field;
      }
    }
    return null;
  }

  int get activeFieldIndex {
    final targetId = activeFieldId;
    if (targetId == null) {
      return -1;
    }
    return fields.indexWhere((f) => f.id == targetId);
  }

  List<DetectedFormField> fieldsForPage(int pageIndex) {
    return fields.where((f) => f.pageIndex == pageIndex).toList();
  }

  List<DetectedFormField> siblingsInRadioGroup(DetectedFormField field) {
    final gid = field.groupId;
    if (gid == null || gid.isEmpty || field.type != FormFieldType.radio) {
      return [field];
    }
    return fields
        .where((f) => f.type == FormFieldType.radio && f.groupId == gid)
        .toList();
  }

  int completedCount(List<EditorElement> elements) {
    return fields
        .where((f) => f.resolveStatus(elements) == FormFieldStatus.completed)
        .length;
  }

  int skippedCount(List<EditorElement> elements) {
    return fields
        .where((f) => f.resolveStatus(elements) == FormFieldStatus.skipped)
        .length;
  }

  int pendingCount(List<EditorElement> elements) {
    return fields
        .where((f) => f.resolveStatus(elements) == FormFieldStatus.pending)
        .length;
  }

  double progress(List<EditorElement> elements) {
    if (fields.isEmpty) {
      return 0.0;
    }
    return completedCount(elements) / fields.length;
  }

  FormSessionState copyWith({
    List<DetectedFormField>? fields,
    String? activeFieldId,
    bool clearActiveField = false,
    bool? isGuidedMode,
    bool? isScanning,
    bool? hasScanned,
    String? scanError,
    bool clearScanError = false,
    DateTime? lastScannedAt,
  }) {
    return FormSessionState(
      fields: fields ?? this.fields,
      activeFieldId:
          clearActiveField ? null : (activeFieldId ?? this.activeFieldId),
      isGuidedMode: isGuidedMode ?? this.isGuidedMode,
      isScanning: isScanning ?? this.isScanning,
      hasScanned: hasScanned ?? this.hasScanned,
      scanError: clearScanError ? null : (scanError ?? this.scanError),
      lastScannedAt: lastScannedAt ?? this.lastScannedAt,
    );
  }

  String toJsonString() {
    return jsonEncode({
      'activeFieldId': activeFieldId,
      'lastScannedAt': lastScannedAt?.toIso8601String(),
      'fields': [for (final f in fields) f.toJson()],
    });
  }

  static FormSessionState? tryDecode(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map) {
        return null;
      }
      final rawFields = decoded['fields'];
      final fields = <DetectedFormField>[];
      if (rawFields is List) {
        for (final item in rawFields) {
          if (item is Map<String, Object?>) {
            fields.add(DetectedFormField.fromJson(item));
          } else if (item is Map) {
            fields.add(
              DetectedFormField.fromJson(
                item.map((k, v) => MapEntry(k.toString(), v)),
              ),
            );
          }
        }
      }
      final rawDate = decoded['lastScannedAt'];
      return FormSessionState(
        fields: fields,
        activeFieldId: decoded['activeFieldId'] as String?,
        hasScanned: true,
        lastScannedAt: rawDate is String ? DateTime.tryParse(rawDate) : null,
      );
    } catch (_) {
      return null;
    }
  }
}
