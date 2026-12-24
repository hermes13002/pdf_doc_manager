import 'dart:typed_data';
import 'dart:ui';

import '../models/detected_form_field.dart';
import 'layout_page_analyzer.dart';

/// A single recognized word/element returned by an on-device OCR engine in
/// rendered image pixel coordinates.
class OcrWord {
  const OcrWord({
    required this.text,
    required this.boundingBox,
  });

  final String text;
  final Rect boundingBox;
}

/// Pure-Dart bridge converting OCR word boxes (image pixels) and detected dark
/// horizontal lines into display-point [LayoutChar]s and [Rect]s so scanned PDFs
/// reuse the exact same [LayoutPageAnalyzer] heuristics as digital PDFs.
abstract final class OcrLayoutMapper {
  /// Maps [words] from a rendered page bitmap ([imageWidth] x [imageHeight])
  /// into PDF display points ([pageWidthPt] x [pageHeightPt]) by distributing
  /// character boxes evenly inside each word rectangle.
  static List<LayoutChar> wordsToLayoutChars({
    required List<OcrWord> words,
    required double imageWidth,
    required double imageHeight,
    required double pageWidthPt,
    required double pageHeightPt,
  }) {
    if (imageWidth <= 0 ||
        imageHeight <= 0 ||
        pageWidthPt <= 0 ||
        pageHeightPt <= 0) {
      return const [];
    }

    final scaleX = pageWidthPt / imageWidth;
    final scaleY = pageHeightPt / imageHeight;
    final chars = <LayoutChar>[];

    for (final word in words) {
      final text = word.text.trim();
      if (text.isEmpty ||
          word.boundingBox.width <= 0 ||
          word.boundingBox.height <= 0) {
        continue;
      }

      final wordRect = Rect.fromLTRB(
        word.boundingBox.left * scaleX,
        word.boundingBox.top * scaleY,
        word.boundingBox.right * scaleX,
        word.boundingBox.bottom * scaleY,
      );

      final charWidth = wordRect.width / text.length;
      for (var i = 0; i < text.length; i++) {
        chars.add(
          LayoutChar(
            char: text[i],
            rect: Rect.fromLTWH(
              wordRect.left + (i * charWidth),
              wordRect.top,
              charWidth,
              wordRect.height,
            ),
          ),
        );
      }
    }

    return chars;
  }

  /// Lightweight dark-pixel scan finding crisp horizontal blank form lines on
  /// a rendered RGBA bitmap (returns lines in **displayed PDF points**).
  ///
  /// Uses a single vertical-band check so thick dark photos, filled bars, and
  /// rows of printed text are rejected while empty underlined form slots pass.
  static List<Rect> detectHorizontalLinesFromRgba({
    required Uint8List rgbaBytes,
    required int imageWidth,
    required int imageHeight,
    required int rowStride,
    required double pageWidthPt,
    required double pageHeightPt,
    int darknessThreshold = 165,
  }) {
    if (imageWidth < 40 ||
        imageHeight < 40 ||
        rowStride < imageWidth * 4 ||
        pageWidthPt <= 0 ||
        pageHeightPt <= 0) {
      return const [];
    }

    final scaleX = pageWidthPt / imageWidth;
    final scaleY = pageHeightPt / imageHeight;
    final minLenPx = (45.0 / scaleX).round().clamp(24, imageWidth);
    final maxLenPx = (pageWidthPt * 0.80 / scaleX).round();
    final maxGapPx = 2; // Tolerates tiny scan speck gaps inside a line.
    final checkAbovePx = (6.0 / scaleY).round().clamp(3, 12);

    bool isDark(int x, int y) {
      final offset = y * rowStride + x * 4;
      if (offset + 2 >= rgbaBytes.length) {
        return false;
      }
      final r = rgbaBytes[offset];
      final g = rgbaBytes[offset + 1];
      final b = rgbaBytes[offset + 2];
      // Fast integer luminance approximation.
      final lum = (r * 3 + g * 6 + b) ~/ 10;
      return lum < darknessThreshold;
    }

    // Collect thin candidate row segments first.
    final rowSegments = <_PixelLine>[];
    final yStep = imageHeight > 900 ? 2 : 1;
    final topSkip = (24.0 / scaleY).round().clamp(0, imageHeight ~/ 4);
    final bottomLimit =
        imageHeight - (24.0 / scaleY).round().clamp(0, imageHeight ~/ 4);

    for (var y = topSkip; y < bottomLimit; y += yStep) {
      var runStart = -1;
      var gapCount = 0;

      void flush(int runEnd) {
        if (runStart == -1) {
          return;
        }
        final width = runEnd - runStart;
        if (width >= minLenPx && width <= maxLenPx) {
          // Verify the band just above the segment is mostly open white space
          // (filters out dark photos and solid shaded banners).
          final sampleY = (y - checkAbovePx).clamp(0, imageHeight - 1);
          var lightCount = 0;
          var totalSamples = 0;
          final xStep = (width ~/ 12).clamp(1, 20);
          for (var sx = runStart; sx < runEnd; sx += xStep) {
            totalSamples++;
            if (!isDark(sx, sampleY)) {
              lightCount++;
            }
          }
          if (totalSamples > 0 && lightCount / totalSamples >= 0.72) {
            rowSegments.add(_PixelLine(yTop: y, yBottom: y, left: runStart, right: runEnd));
          }
        }
        runStart = -1;
        gapCount = 0;
      }

      for (var x = 0; x < imageWidth; x++) {
        if (isDark(x, y)) {
          if (runStart == -1) {
            runStart = x;
          }
          gapCount = 0;
        } else if (runStart != -1) {
          gapCount++;
          if (gapCount > maxGapPx) {
            flush(x - gapCount);
          }
        }
      }
      if (runStart != -1) {
        flush(imageWidth - gapCount);
      }
    }

    // Merge vertically adjacent hits belonging to the same physical line stroke.
    final merged = <_PixelLine>[];
    final maxMergeDeltaY = yStep + 2;
    for (final seg in rowSegments) {
      var matched = false;
      for (var i = merged.length - 1; i >= 0; i--) {
        final existing = merged[i];
        if (seg.yTop - existing.yBottom > maxMergeDeltaY) {
          break;
        }
        final overlapsX = seg.left <= existing.right + 8 &&
            seg.right >= existing.left - 8;
        if (overlapsX) {
          merged[i] = _PixelLine(
            yTop: existing.yTop,
            yBottom: seg.yBottom,
            left: seg.left < existing.left ? seg.left : existing.left,
            right: seg.right > existing.right ? seg.right : existing.right,
          );
          matched = true;
          break;
        }
      }
      if (!matched) {
        merged.add(seg);
      }
    }

    final result = <Rect>[];
    final maxThicknessPt = 4.5;
    for (final line in merged) {
      final thicknessPt = ((line.yBottom - line.yTop) + 1) * scaleY;
      if (thicknessPt > maxThicknessPt) {
        continue;
      }
      result.add(
        Rect.fromLTRB(
          line.left * scaleX,
          line.yTop * scaleY,
          line.right * scaleX,
          (line.yBottom + 1) * scaleY,
        ),
      );
    }

    return result;
  }

  /// Runs [LayoutPageAnalyzer.analyzePage] on OCR-extracted words (plus optional
  /// detected bitmap horizontal lines) and re-tags every detected field as
  /// coming from [FormDetectionSource.ocrLayout].
  static List<DetectedFormField> analyzeOcrPage({
    required int pageIndex,
    required List<OcrWord> words,
    required double imageWidth,
    required double imageHeight,
    required double pageWidthPt,
    required double pageHeightPt,
    List<Rect> horizontalLines = const [],
  }) {
    final chars = wordsToLayoutChars(
      words: words,
      imageWidth: imageWidth,
      imageHeight: imageHeight,
      pageWidthPt: pageWidthPt,
      pageHeightPt: pageHeightPt,
    );
    if (chars.isEmpty) {
      return const [];
    }

    final rawFields = LayoutPageAnalyzer.analyzePage(
      pageIndex: pageIndex,
      pageWidth: pageWidthPt,
      pageHeight: pageHeightPt,
      chars: chars,
      horizontalLines: horizontalLines,
    );

    return [
      for (var i = 0; i < rawFields.length; i++)
        rawFields[i].copyWith(
          id: 'ocr_p${pageIndex}_f$i',
          source: FormDetectionSource.ocrLayout,
          confidence: FormFieldConfidence.medium,
        ),
    ];
  }
}

class _PixelLine {
  const _PixelLine({
    required this.yTop,
    required this.yBottom,
    required this.left,
    required this.right,
  });

  final int yTop;
  final int yBottom;
  final int left;
  final int right;
}
