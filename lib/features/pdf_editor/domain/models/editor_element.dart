import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Supported insertable annotation/editing element types in GED.
enum EditorElementType {
  text('Text'),
  drawnSignature('Signature'),
  importedSignature('Signature'),
  date('Date'),
  checkmark('Checkmark'),
  radioMark('Radio mark');

  const EditorElementType(this.label);

  final String label;

  bool get isSignature =>
      this == EditorElementType.drawnSignature ||
      this == EditorElementType.importedSignature;

  bool get isTextual =>
      this == EditorElementType.text || this == EditorElementType.date;

  static EditorElementType fromName(String? name) {
    return EditorElementType.values.firstWhere(
      (t) => t.name == name,
      orElse: () => EditorElementType.text,
    );
  }
}

/// Immutable representation of a single element placed on a PDF page.
///
/// Coordinates ([x], [y], [width], [height]) are stored in **PDF page points**
/// relative to the displayed page's top-left corner, so elements remain locked
/// to the exact PDF position regardless of screen size, scrolling, or zoom.
@immutable
class EditorElement {
  const EditorElement({
    required this.id,
    required this.pageIndex,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.type,
    this.text,
    this.imagePath,
    this.fontSize = 16.0,
    this.colorValue = 0xFF252A26,
    this.rotation = 0.0,
  });

  final String id;

  /// Zero-based PDF page index.
  final int pageIndex;

  /// Left offset in PDF points from the displayed page's left edge.
  final double x;

  /// Top offset in PDF points from the displayed page's top edge.
  final double y;

  /// Element width in PDF points.
  final double width;

  /// Element height in PDF points.
  final double height;

  final EditorElementType type;

  /// Text payload for [EditorElementType.text] and [EditorElementType.date].
  final String? text;

  /// Local filesystem path for signature image elements.
  final String? imagePath;

  /// Font size in PDF points for textual elements.
  final double fontSize;

  /// ARGB color value used for text, date, or checkmark stroke.
  final int colorValue;

  /// Clockwise rotation in degrees.
  final double rotation;

  EditorElement copyWith({
    String? id,
    int? pageIndex,
    double? x,
    double? y,
    double? width,
    double? height,
    EditorElementType? type,
    String? text,
    String? imagePath,
    double? fontSize,
    int? colorValue,
    double? rotation,
  }) {
    return EditorElement(
      id: id ?? this.id,
      pageIndex: pageIndex ?? this.pageIndex,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      type: type ?? this.type,
      text: text ?? this.text,
      imagePath: imagePath ?? this.imagePath,
      fontSize: fontSize ?? this.fontSize,
      colorValue: colorValue ?? this.colorValue,
      rotation: rotation ?? this.rotation,
    );
  }

  /// Clamps position and size safely within the page bounds.
  EditorElement clampToPage({
    required double pageWidth,
    required double pageHeight,
    double minSize = 18.0,
  }) {
    final safeW = width.clamp(minSize, pageWidth);
    final safeH = height.clamp(minSize, pageHeight);
    final safeX = x.clamp(0.0, (pageWidth - safeW).clamp(0.0, pageWidth));
    final safeY = y.clamp(0.0, (pageHeight - safeH).clamp(0.0, pageHeight));
    return copyWith(x: safeX, y: safeY, width: safeW, height: safeH);
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'pageIndex': pageIndex,
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'type': type.name,
        'text': text,
        'imagePath': imagePath,
        'fontSize': fontSize,
        'colorValue': colorValue,
        'rotation': rotation,
      };

  factory EditorElement.fromJson(Map<String, Object?> json) {
    return EditorElement(
      id: json['id'] as String,
      pageIndex: (json['pageIndex'] as num).toInt(),
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      type: EditorElementType.fromName(json['type'] as String?),
      text: json['text'] as String?,
      imagePath: json['imagePath'] as String?,
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 16.0,
      colorValue: (json['colorValue'] as num?)?.toInt() ?? 0xFF252A26,
      rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
    );
  }

  static String encodeList(List<EditorElement> elements) {
    return jsonEncode([for (final e in elements) e.toJson()]);
  }

  static List<EditorElement> decodeList(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List) {
        return const [];
      }
      return [
        for (final item in decoded)
          if (item is Map<String, Object?>) EditorElement.fromJson(item),
      ];
    } catch (_) {
      return const [];
    }
  }
}
