import 'dart:ui';

import '../models/detected_form_field.dart';
import 'form_detection_engine.dart';

/// A single extracted character with its display-space bounding box.
class LayoutChar {
  const LayoutChar({
    required this.char,
    required this.rect,
  });

  final String char;
  final Rect rect;
}

/// Pure-Dart heuristic analyzer that turns extracted text characters and simple
/// vector geometry (horizontal lines and small square boxes) from a single
/// non-interactive digital PDF page into [DetectedFormField] candidates.
///
/// Designed to be conservative and low-noise: decorative dividers, ordinary
/// prose lines, and duplicate overlapping candidates are filtered out.
abstract final class LayoutPageAnalyzer {
  static final RegExp _underscoreBlankRun = RegExp(r'_{3,}|\.{5,}');
  static final RegExp _dateSlashBlank = RegExp(r'_{2,}\s*/\s*_{2,}(\s*/\s*_{2,})?');
  static final RegExp _checkboxGlyph = RegExp(r'[\u2610\u25A1\u25A2\u274F\u2750]');
  static final RegExp _bracketCheckbox = RegExp(r'\[\s{0,2}\]|\(\s{1,2}\)');

  /// High-signal keywords that justify treating a trailing-colon label with
  /// empty space to its right as a fillable input field.
  static final RegExp _formLabelCue = RegExp(
    r'\b('
    r'name|first|middle|last|surname|email|e-mail|phone|tel|telephone|mobile|'
    r'cell|whatsapp|address|street|city|town|state|province|region|zip|postal|'
    r'postcode|country|date|dob|birth|birthdate|signature|sign|company|'
    r'organization|organisation|employer|occupation|job|title|position|'
    r'department|nationality|gender|sex|age|id|number|no|code|notes|comments|'
    r'reason|purpose|school|university|degree|contact|referee|reference|'
    r'emergency|guardian|parent|spouse|witness|landlord|city/town|amount|total|'
    r'account|salary|income|start|end|signed|printed'
    r')\b',
    caseSensitive: false,
  );

  /// Analyzes one page in **displayed PDF points** (top-left origin).
  static List<DetectedFormField> analyzePage({
    required int pageIndex,
    required double pageWidth,
    required double pageHeight,
    required List<LayoutChar> chars,
    List<Rect> horizontalLines = const [],
    List<Rect> smallBoxes = const [],
  }) {
    final candidates = <_Candidate>[];
    final lines = _groupCharsIntoLines(chars);

    // 1. Detect inline blank runs (____, ....., ___/___/___) and checkbox glyphs
    //    or bracket checkboxes ([ ], ( )) directly from text lines.
    for (final line in lines) {
      _detectInlineBlanks(
        pageIndex: pageIndex,
        pageWidth: pageWidth,
        line: line,
        out: candidates,
      );
      _detectInlineCheckboxes(
        pageIndex: pageIndex,
        pageWidth: pageWidth,
        line: line,
        out: candidates,
      );
    }

    // 2. Detect vector small square boxes (printed checkboxes).
    _detectVectorCheckboxes(
      pageIndex: pageIndex,
      pageWidth: pageWidth,
      lines: lines,
      smallBoxes: smallBoxes,
      out: candidates,
    );

    // 3. Detect drawn horizontal input lines paired with a label on the left or above.
    _detectVectorInputLines(
      pageIndex: pageIndex,
      pageWidth: pageWidth,
      pageHeight: pageHeight,
      lines: lines,
      horizontalLines: horizontalLines,
      out: candidates,
    );

    // 4. Detect trailing-colon form labels followed by wide empty space on the same row.
    _detectTrailingColonFields(
      pageIndex: pageIndex,
      pageWidth: pageWidth,
      lines: lines,
      out: candidates,
    );

    // Deduplicate overlapping candidates, keeping higher-priority signals first.
    final deduped = _deduplicate(candidates);

    final fields = <DetectedFormField>[];
    for (var i = 0; i < deduped.length; i++) {
      final c = deduped[i];
      fields.add(
        DetectedFormField(
          id: 'layout_p${pageIndex}_f$i',
          pageIndex: pageIndex,
          x: c.rect.left.clamp(0.0, pageWidth),
          y: c.rect.top.clamp(0.0, pageHeight),
          width: c.rect.width.clamp(12.0, pageWidth),
          height: c.rect.height.clamp(12.0, pageHeight),
          type: c.type,
          label: c.label,
          source: FormDetectionSource.digitalLayout,
          confidence: c.confidence,
        ),
      );
    }

    return FormDetectionEngine.sortInReadingOrder(fields);
  }

  static List<_TextLine> _groupCharsIntoLines(List<LayoutChar> chars) {
    final visible = chars
        .where(
          (c) =>
              c.char.isNotEmpty &&
              c.char != '\r' &&
              c.char != '\n' &&
              c.rect.width >= 0 &&
              c.rect.height >= 0,
        )
        .toList();
    if (visible.isEmpty) {
      return const [];
    }

    visible.sort((a, b) {
      final yDiff = (a.rect.center.dy - b.rect.center.dy).abs();
      if (yDiff > 4.5) {
        return a.rect.center.dy.compareTo(b.rect.center.dy);
      }
      return a.rect.left.compareTo(b.rect.left);
    });

    final grouped = <List<LayoutChar>>[];
    for (final ch in visible) {
      if (grouped.isEmpty) {
        grouped.add([ch]);
        continue;
      }
      final current = grouped.last;
      final avgY =
          current.fold<double>(0, (sum, c) => sum + c.rect.center.dy) /
              current.length;
      if ((ch.rect.center.dy - avgY).abs() <= 5.0) {
        current.add(ch);
      } else {
        grouped.add([ch]);
      }
    }

    final result = <_TextLine>[];
    for (final row in grouped) {
      row.sort((a, b) => a.rect.left.compareTo(b.rect.left));
      // Use character height (never thin glyph width like 'i'/'l') to decide
      // whether a physical gap represents a word space.
      final avgHeight =
          row.fold<double>(0, (sum, c) => sum + c.rect.height) / row.length;
      final spaceThreshold = (avgHeight * 0.24).clamp(2.2, 5.5);

      final buf = StringBuffer();
      final charRects = <Rect>[];
      for (var i = 0; i < row.length; i++) {
        final ch = row[i];
        if (i > 0) {
          final prev = row[i - 1];
          final gap = ch.rect.left - prev.rect.right;
          if (gap > spaceThreshold && prev.char != ' ' && ch.char != ' ') {
            buf.write(' ');
            charRects.add(
              Rect.fromLTRB(
                prev.rect.right,
                prev.rect.top,
                ch.rect.left,
                prev.rect.bottom,
              ),
            );
          }
        }
        buf.write(ch.char);
        charRects.add(ch.rect);
      }

      final text = buf.toString();
      if (text.trim().isEmpty) {
        continue;
      }
      final bounds = row
          .map((c) => c.rect)
          .reduce((a, b) => a.expandToInclude(b));
      result.add(_TextLine(text: text, charRects: charRects, bounds: bounds));
    }

    return result;
  }

  static void _detectInlineBlanks({
    required int pageIndex,
    required double pageWidth,
    required _TextLine line,
    required List<_Candidate> out,
  }) {
    final text = line.text;
    // Match date slash blanks (___/___/____) first so they don't split into 3 fields.
    final usedRanges = <(int, int)>[];
    for (final match in _dateSlashBlank.allMatches(text)) {
      usedRanges.add((match.start, match.end));
      _addBlankMatch(
        line: line,
        start: match.start,
        end: match.end,
        pageWidth: pageWidth,
        forceDate: true,
        out: out,
      );
    }

    for (final match in _underscoreBlankRun.allMatches(text)) {
      final overlaps =
          usedRanges.any((r) => match.start < r.$2 && match.end > r.$1);
      if (overlaps) {
        continue;
      }
      _addBlankMatch(
        line: line,
        start: match.start,
        end: match.end,
        pageWidth: pageWidth,
        forceDate: false,
        out: out,
      );
    }
  }

  static void _addBlankMatch({
    required _TextLine line,
    required int start,
    required int end,
    required double pageWidth,
    required bool forceDate,
    required List<_Candidate> out,
  }) {
    final blankRect = line.rectForRange(start, end);
    if (blankRect == null || blankRect.width < 26) {
      return;
    }
    // Ignore full-width decorative underscore divider rules with no label.
    final labelSlice = _extractLabelBefore(line, start);
    if (blankRect.width > pageWidth * 0.80 && labelSlice == null) {
      return;
    }
    final cleanedLabel = FormDetectionEngine.cleanNearbyLabel(labelSlice);
    if (cleanedLabel == null) {
      return;
    }

    final type = forceDate
        ? FormFieldType.date
        : FormDetectionEngine.refineTextFieldType(label: cleanedLabel);

    final fieldRect = _fieldRectOnBaseline(
      left: blankRect.left,
      right: blankRect.right,
      baselineBottom: blankRect.bottom,
      type: type,
      lineHeight: line.bounds.height,
    );

    out.add(
      _Candidate(
        rect: fieldRect,
        type: type,
        label: cleanedLabel,
        priority: 3,
        confidence: FormFieldConfidence.high,
      ),
    );
  }

  static void _detectInlineCheckboxes({
    required int pageIndex,
    required double pageWidth,
    required _TextLine line,
    required List<_Candidate> out,
  }) {
    final text = line.text;
    final matches = <RegExpMatch>[
      ..._checkboxGlyph.allMatches(text),
      ..._bracketCheckbox.allMatches(text),
    ]..sort((a, b) => a.start.compareTo(b.start));

    for (var i = 0; i < matches.length; i++) {
      final m = matches[i];
      final rawBoxRect = line.rectForRange(m.start, m.end);
      if (rawBoxRect == null) {
        continue;
      }
      final nextStart = i + 1 < matches.length ? matches[i + 1].start : text.length;
      final rightText = text.substring(m.end, nextStart);
      final cleaned = FormDetectionEngine.cleanNearbyLabel(rightText);
      if (cleaned == null) {
        continue;
      }
      final size = rawBoxRect.height.clamp(12.0, 18.0);
      final boxRect = Rect.fromCenter(
        center: rawBoxRect.center,
        width: size,
        height: size,
      );
      out.add(
        _Candidate(
          rect: boxRect,
          type: FormFieldType.checkbox,
          label: cleaned,
          priority: 4,
          confidence: FormFieldConfidence.high,
        ),
      );
    }
  }

  static void _detectVectorCheckboxes({
    required int pageIndex,
    required double pageWidth,
    required List<_TextLine> lines,
    required List<Rect> smallBoxes,
    required List<_Candidate> out,
  }) {
    // Sort boxes left-to-right per row so neighbor clamping works cleanly.
    final sortedBoxes = List<Rect>.from(smallBoxes)
      ..sort((a, b) {
        final yDiff = (a.center.dy - b.center.dy).abs();
        if (yDiff > 6.0) {
          return a.center.dy.compareTo(b.center.dy);
        }
        return a.left.compareTo(b.left);
      });

    for (var i = 0; i < sortedBoxes.length; i++) {
      final box = sortedBoxes[i];
      var maxRight = box.right + 160;
      for (var j = 0; j < sortedBoxes.length; j++) {
        if (i == j) {
          continue;
        }
        final other = sortedBoxes[j];
        if ((other.center.dy - box.center.dy).abs() <= 8.0 &&
            other.left > box.right - 1 &&
            other.left - 2 < maxRight) {
          maxRight = other.left - 2;
        }
      }

      final label = _findTextInRect(
        lines,
        Rect.fromLTRB(box.right + 2, box.top - 4, maxRight, box.bottom + 4),
      );
      if (label == null) {
        continue;
      }

      out.add(
        _Candidate(
          rect: box,
          type: FormFieldType.checkbox,
          label: label,
          priority: 4,
          confidence: FormFieldConfidence.high,
        ),
      );
    }
  }

  static void _detectVectorInputLines({
    required int pageIndex,
    required double pageWidth,
    required double pageHeight,
    required List<_TextLine> lines,
    required List<Rect> horizontalLines,
    required List<_Candidate> out,
  }) {
    for (final hLine in horizontalLines) {
      // Skip full-page decorative dividers and header/footer rules.
      if (hLine.width < 45 || hLine.width > pageWidth * 0.80) {
        continue;
      }
      if (hLine.top < 24 || hLine.top > pageHeight - 28) {
        continue;
      }

      // Check label immediately to the left on the same row.
      String? label = _findTextInRect(
        lines,
        Rect.fromLTRB(
          (hLine.left - 180).clamp(0.0, hLine.left),
          hLine.top - 16,
          hLine.left - 2,
          hLine.bottom + 4,
        ),
      );

      // If no left label, look for a short printed label immediately above the line.
      if (label == null) {
        final above = _findTextInRect(
          lines,
          Rect.fromLTRB(
            hLine.left - 4,
            (hLine.top - 34).clamp(0.0, hLine.top),
            (hLine.right + 8).clamp(0.0, pageWidth),
            hLine.top - 2,
          ),
        );
        if (above != null && above.length <= 36) {
          label = above;
        }
      }

      if (label == null) {
        continue;
      }

      // Skip long title/sentence underlines that aren't form labels.
      final wordCount = label.split(RegExp(r'\s+')).length;
      if (wordCount > 6 && !_formLabelCue.hasMatch(label)) {
        continue;
      }

      final type = FormDetectionEngine.refineTextFieldType(label: label);
      final fieldRect = _fieldRectOnBaseline(
        left: hLine.left,
        right: hLine.right,
        baselineBottom: hLine.top,
        type: type,
        lineHeight: 14.0,
      );

      out.add(
        _Candidate(
          rect: fieldRect,
          type: type,
          label: label,
          priority: 2,
          confidence: FormFieldConfidence.medium,
        ),
      );
    }
  }

  static void _detectTrailingColonFields({
    required int pageIndex,
    required double pageWidth,
    required List<_TextLine> lines,
    required List<_Candidate> out,
  }) {
    for (final line in lines) {
      // Split a line into segments separated by wide horizontal gaps (> 20pt).
      final segments = _splitLineIntoSegments(line);
      for (var i = 0; i < segments.length; i++) {
        final seg = segments[i];
        final trimmed = seg.text.trim();
        if (!trimmed.endsWith(':') || trimmed.length < 3 || trimmed.length > 42) {
          continue;
        }
        // Ignore sentences or labels that already contain blank underscores.
        if (trimmed.contains('___') || trimmed.split(RegExp(r'\s+')).length > 5) {
          continue;
        }
        final cleaned = FormDetectionEngine.cleanNearbyLabel(trimmed);
        if (cleaned == null || !_formLabelCue.hasMatch(cleaned)) {
          continue;
        }

        final rightLimit = i + 1 < segments.length
            ? segments[i + 1].rect.left - 8
            : pageWidth - 36;
        final availableWidth = rightLimit - (seg.rect.right + 6);
        if (availableWidth < 70) {
          continue;
        }

        final type = FormDetectionEngine.refineTextFieldType(label: cleaned);
        final fieldHeight =
            type == FormFieldType.signature ? 44.0 : seg.rect.height.clamp(16.0, 24.0);
        final top = type == FormFieldType.signature
            ? (seg.rect.bottom - fieldHeight).clamp(0.0, seg.rect.top)
            : seg.rect.top - 2;

        out.add(
          _Candidate(
            rect: Rect.fromLTWH(
              seg.rect.right + 6,
              top,
              availableWidth.clamp(70.0, 280.0),
              fieldHeight,
            ),
            type: type,
            label: cleaned,
            priority: 1,
            confidence: FormFieldConfidence.medium,
          ),
        );
      }
    }
  }

  static List<_LineSegment> _splitLineIntoSegments(_TextLine line) {
    final segments = <_LineSegment>[];
    var segStart = 0;
    for (var i = 1; i < line.text.length; i++) {
      final prevRect = line.charRects[i - 1];
      final currRect = line.charRects[i];
      if (currRect.left - prevRect.right > 20.0) {
        final piece = line.text.substring(segStart, i);
        final rect = line.rectForRange(segStart, i);
        if (piece.trim().isNotEmpty && rect != null) {
          segments.add(_LineSegment(text: piece, rect: rect));
        }
        segStart = i;
      }
    }
    final tail = line.text.substring(segStart);
    final tailRect = line.rectForRange(segStart, line.text.length);
    if (tail.trim().isNotEmpty && tailRect != null) {
      segments.add(_LineSegment(text: tail, rect: tailRect));
    }
    return segments;
  }

  static String? _extractLabelBefore(_TextLine line, int blankStart) {
    if (blankStart <= 0) {
      return null;
    }
    // Walk backwards from the blank start and stop at any large physical gap
    // (> 18pt) or earlier blank run so side-by-side fields keep clean labels.
    var segStart = 0;
    for (var i = blankStart - 1; i > 0; i--) {
      final prevRect = line.charRects[i - 1];
      final currRect = line.charRects[i];
      if (currRect.left - prevRect.right > 18.0 ||
          (line.text[i - 1] == '_' && i + 1 < blankStart)) {
        segStart = i;
        break;
      }
    }
    var prefix = line.text.substring(segStart, blankStart).trim();
    final lastBlankEnd = prefix.lastIndexOf('__');
    if (lastBlankEnd != -1) {
      prefix = prefix.substring(lastBlankEnd + 2).trim();
    }
    final parts = prefix.split(RegExp(r'\s{3,}'));
    final slice = parts.last.trim();
    return slice.isEmpty ? null : slice;
  }

  static String? _findTextInRect(List<_TextLine> lines, Rect region) {
    final fragments = <String>[];
    for (final line in lines) {
      if (line.bounds.bottom < region.top || line.bounds.top > region.bottom) {
        continue;
      }
      final buf = StringBuffer();
      for (var i = 0; i < line.text.length; i++) {
        final r = line.charRects[i];
        if (r.center.dx >= region.left &&
            r.center.dx <= region.right &&
            r.center.dy >= region.top &&
            r.center.dy <= region.bottom) {
          buf.write(line.text[i]);
        }
      }
      final text = buf.toString().trim();
      if (text.isNotEmpty) {
        fragments.add(text);
      }
    }
    if (fragments.isEmpty) {
      return null;
    }
    return FormDetectionEngine.cleanNearbyLabel(fragments.join(' '));
  }

  static Rect _fieldRectOnBaseline({
    required double left,
    required double right,
    required double baselineBottom,
    required FormFieldType type,
    required double lineHeight,
  }) {
    final height = type == FormFieldType.signature
        ? 46.0
        : lineHeight.clamp(16.0, 22.0);
    return Rect.fromLTRB(
      left,
      (baselineBottom - height).clamp(0.0, baselineBottom),
      right,
      baselineBottom + 2,
    );
  }

  static List<_Candidate> _deduplicate(List<_Candidate> raw) {
    final ordered = List<_Candidate>.from(raw)
      ..sort((a, b) => b.priority.compareTo(a.priority));
    final kept = <_Candidate>[];
    for (final candidate in ordered) {
      final overlaps = kept.any((existing) {
        if (!_rectsOverlapSignificantly(existing.rect, candidate.rect)) {
          return false;
        }
        return true;
      });
      if (!overlaps) {
        kept.add(candidate);
      }
    }
    return kept;
  }

  static bool _rectsOverlapSignificantly(Rect a, Rect b) {
    final inter = a.intersect(b);
    if (inter.width <= 0 || inter.height <= 0) {
      return false;
    }
    final interArea = inter.width * inter.height;
    final minArea = (a.width * a.height < b.width * b.height)
        ? a.width * a.height
        : b.width * b.height;
    return minArea > 0 && (interArea / minArea) > 0.35;
  }
}

class _TextLine {
  const _TextLine({
    required this.text,
    required this.charRects,
    required this.bounds,
  });

  final String text;
  final List<Rect> charRects;
  final Rect bounds;

  Rect? rectForRange(int start, int end) {
    final s = start.clamp(0, charRects.length);
    final e = end.clamp(0, charRects.length);
    if (s >= e) {
      return null;
    }
    Rect? acc;
    for (var i = s; i < e; i++) {
      final r = charRects[i];
      acc = acc == null ? r : acc.expandToInclude(r);
    }
    return acc;
  }
}

class _LineSegment {
  const _LineSegment({required this.text, required this.rect});

  final String text;
  final Rect rect;
}

class _Candidate {
  const _Candidate({
    required this.rect,
    required this.type,
    required this.label,
    required this.priority,
    required this.confidence,
  });

  final Rect rect;
  final FormFieldType type;
  final String label;
  final int priority;
  final FormFieldConfidence confidence;
}
