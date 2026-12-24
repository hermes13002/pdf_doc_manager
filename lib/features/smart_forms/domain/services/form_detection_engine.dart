import '../models/detected_form_field.dart';

/// Pluggable interface for PDF form-field detection strategies (AcroForm,
/// digital layout heuristics, and future on-device OCR).
abstract class FormFieldDetector {
  FormDetectionSource get source;

  Future<List<DetectedFormField>> detectFields(
    String pdfFilePath, {
    Set<int> skipPages = const {},
  });
}

/// Orchestrates form-field detectors and normalizes results into reading order.
///
/// Higher-priority detectors (like [NativeAcroFormDetector]) claim their pages
/// so fallback detectors (like digital layout heuristics) only analyze pages
/// that do not already contain interactive form fields.
class FormDetectionEngine {
  FormDetectionEngine({required this._detectors});

  final List<FormFieldDetector> _detectors;

  /// Scans [pdfFilePath] across registered detectors, returning fields sorted
  /// in natural reading order (page → row band → left-to-right).
  Future<List<DetectedFormField>> scanDocument(String pdfFilePath) async {
    final collected = <DetectedFormField>[];
    final claimedPages = <int>{};
    for (final detector in _detectors) {
      final found = await detector.detectFields(
        pdfFilePath,
        skipPages: Set<int>.unmodifiable(claimedPages),
      );
      collected.addAll(found);
      for (final field in found) {
        claimedPages.add(field.pageIndex);
      }
    }
    return sortInReadingOrder(collected);
  }

  /// Sorts detected fields top-to-bottom within loose horizontal row bands so
  /// slightly misaligned adjacent fields (like First Name / Last Name) stay in
  /// left-to-right reading order.
  static List<DetectedFormField> sortInReadingOrder(
    List<DetectedFormField> fields,
  ) {
    final sorted = List<DetectedFormField>.from(fields);
    sorted.sort((a, b) {
      final pageCmp = a.pageIndex.compareTo(b.pageIndex);
      if (pageCmp != 0) {
        return pageCmp;
      }
      final rowDiff = (a.y - b.y).abs();
      if (rowDiff > 14.0) {
        return a.y.compareTo(b.y);
      }
      final xCmp = a.x.compareTo(b.x);
      if (xCmp != 0) {
        return xCmp;
      }
      return a.y.compareTo(b.y);
    });
    return sorted;
  }

  /// Turns raw PDF field names such as
  /// `topmostSubform[0].Page1[0].first_name[0]` into readable labels like
  /// `First Name`. Returns `null` for cryptic auto-generated names such as
  /// `Text1`, `Field_12`, `undefined_4`, or `Check Box3`.
  static String? humanizeFieldName(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }

    // Take the leaf segment of dotted XFA/AcroForm hierarchies.
    final segments = raw.split('.');
    var candidate = segments.last;
    candidate = candidate.replaceAll(RegExp(r'\[\d+\]'), '');
    candidate = candidate.replaceAll(RegExp(r'[_]+'), ' ');
    // Insert spaces between camelCase boundaries.
    candidate = candidate.replaceAllMapped(
      RegExp(r'([a-z])([A-Z])'),
      (m) => '${m.group(1)} ${m.group(2)}',
    );
    candidate = candidate.replaceAll(RegExp(r'\s+'), ' ').trim();

    if (candidate.isEmpty) {
      return null;
    }

    final lower = candidate.toLowerCase();
    // Reject meaningless auto-generated PDF field names.
    final isCryptic = RegExp(
      r'^(text|field|checkbox|check box|radio|radiobutton|radio button|btn|button|undefined|untitled|combobox|listbox|dropdown|row|col|f\d+|sig|signature box)\s*\d*$',
    ).hasMatch(lower) ||
        RegExp(r'^[\d\s\-_]+$').hasMatch(lower) ||
        lower.length < 2;
    if (isCryptic) {
      return null;
    }

    // Title-case each word unless it is an acronym like DOB or ZIP.
    final words = candidate.split(' ').map((word) {
      if (word.isEmpty) {
        return word;
      }
      if (word.length <= 4 && word == word.toUpperCase()) {
        return word;
      }
      return '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';
    });
    return words.join(' ');
  }

  /// Cleans extracted nearby printed PDF text into a crisp field label.
  static String? cleanNearbyLabel(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    var text = raw
        .replaceAll(RegExp(r'[\r\n\t]+'), ' ')
        .replaceAll(RegExp(r'[_]{2,}'), ' ')
        .replaceAll(RegExp(r'\.{2,}'), ' ')
        .replaceAll(RegExp(r'[☐□✓✔☑]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    // Strip trailing colons, asterisks, and stray punctuation.
    text = text.replaceAll(RegExp(r'[\s:*\-–—]+$'), '').trim();
    text = text.replaceAll(RegExp(r'^[\s:*\-–—]+'), '').trim();

    if (text.length < 2 || text.length > 64) {
      return null;
    }
    if (RegExp(r'^[\d\s/.,\-]+$').hasMatch(text)) {
      return null;
    }
    return text;
  }

  /// Infers whether a textual field should open a date picker or signature sheet.
  static FormFieldType refineTextFieldType({
    required String label,
    String? rawFieldName,
  }) {
    final combined = '$label ${rawFieldName ?? ''}'.toLowerCase();
    if (RegExp(r'\b(signature|sign here|applicant sign|authorized sign)\b')
            .hasMatch(combined) &&
        !combined.contains('date')) {
      return FormFieldType.signature;
    }
    if (RegExp(r'\b(date|dob|birth\s*date|birthdate|d\.o\.b)\b')
        .hasMatch(combined)) {
      return FormFieldType.date;
    }
    return FormFieldType.text;
  }
}
