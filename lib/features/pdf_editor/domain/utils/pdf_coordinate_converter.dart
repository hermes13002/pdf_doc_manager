import 'dart:ui';

/// Converts coordinates between displayed page overlay space (top-left origin,
/// screen pixels) and PDFium page space (bottom-left origin, PDF points).
abstract final class PdfCoordinateConverter {
  /// Converts a local overlay offset within [pageRect] to PDF display points
  /// (top-left origin).
  static Offset screenToDisplayPoints({
    required Offset localPosition,
    required Size pageRectSize,
    required double pageWidthPt,
    required double pageHeightPt,
  }) {
    if (pageRectSize.width <= 0 || pageRectSize.height <= 0) {
      return Offset.zero;
    }
    return Offset(
      localPosition.dx * (pageWidthPt / pageRectSize.width),
      localPosition.dy * (pageHeightPt / pageRectSize.height),
    );
  }

  /// Converts a delta drag offset in screen pixels to PDF display points.
  static Offset screenDeltaToDisplayDelta({
    required Offset delta,
    required Size pageRectSize,
    required double pageWidthPt,
    required double pageHeightPt,
  }) {
    return screenToDisplayPoints(
      localPosition: delta,
      pageRectSize: pageRectSize,
      pageWidthPt: pageWidthPt,
      pageHeightPt: pageHeightPt,
    );
  }

  /// Converts an element rectangle in PDF display points (top-left origin)
  /// to a PDFium rectangle (bottom-left origin), accounting for [rotationQuarterTurns]
  /// (`0` = 0°, `1` = 90°, `2` = 180°, `3` = 270° clockwise as returned by
  /// `FPDFPage_GetRotation`).
  static Rect displayRectToPdfRect({
    required Rect displayRect,
    required double unrotatedPageWidth,
    required double unrotatedPageHeight,
    int rotationQuarterTurns = 0,
  }) {
    final rot = rotationQuarterTurns % 4;

    if (rot == 0) {
      final bottom = unrotatedPageHeight - displayRect.top - displayRect.height;
      return Rect.fromLTWH(
        displayRect.left,
        bottom,
        displayRect.width,
        displayRect.height,
      );
    }

    // For rotated pages, map the two opposite corners back into unrotated PDF space.
    Offset mapCorner(Offset displayPt) {
      return switch (rot) {
        1 => Offset(
            unrotatedPageWidth - displayPt.dy,
            unrotatedPageHeight - displayPt.dx,
          ),
        2 => Offset(
            unrotatedPageWidth - displayPt.dx,
            displayPt.dy,
          ),
        3 => Offset(
            displayPt.dy,
            displayPt.dx,
          ),
        _ => Offset(
            displayPt.dx,
            unrotatedPageHeight - displayPt.dy,
          ),
      };
    }

    final p1 = mapCorner(displayRect.topLeft);
    final p2 = mapCorner(displayRect.bottomRight);
    final left = p1.dx < p2.dx ? p1.dx : p2.dx;
    final right = p1.dx > p2.dx ? p1.dx : p2.dx;
    final bottom = p1.dy < p2.dy ? p1.dy : p2.dy;
    final top = p1.dy > p2.dy ? p1.dy : p2.dy;

    return Rect.fromLTRB(left, bottom, right, top);
  }

  /// Inverse of [displayRectToPdfRect]: converts an unrotated PDFium rectangle
  /// (`left`, `bottom`, `right`, `top` with bottom-left origin) into displayed
  /// page points (top-left origin), accounting for [rotationQuarterTurns]
  /// (`0` = 0°, `1` = 90°, `2` = 180°, `3` = 270° clockwise).
  static Rect pdfRectToDisplayRect({
    required double left,
    required double bottom,
    required double right,
    required double top,
    required double unrotatedPageWidth,
    required double unrotatedPageHeight,
    int rotationQuarterTurns = 0,
  }) {
    final rot = rotationQuarterTurns % 4;

    if (rot == 0) {
      final minX = left < right ? left : right;
      final maxX = left > right ? left : right;
      final minY = bottom < top ? bottom : top;
      final maxY = bottom > top ? bottom : top;
      return Rect.fromLTRB(
        minX,
        unrotatedPageHeight - maxY,
        maxX,
        unrotatedPageHeight - minY,
      );
    }

    Offset mapCorner(Offset pdfPt) {
      return switch (rot) {
        1 => Offset(
            unrotatedPageHeight - pdfPt.dy,
            unrotatedPageWidth - pdfPt.dx,
          ),
        2 => Offset(
            unrotatedPageWidth - pdfPt.dx,
            pdfPt.dy,
          ),
        3 => Offset(
            pdfPt.dy,
            pdfPt.dx,
          ),
        _ => Offset(
            pdfPt.dx,
            unrotatedPageHeight - pdfPt.dy,
          ),
      };
    }

    final p1 = mapCorner(Offset(left, bottom));
    final p2 = mapCorner(Offset(right, top));
    final dispLeft = p1.dx < p2.dx ? p1.dx : p2.dx;
    final dispRight = p1.dx > p2.dx ? p1.dx : p2.dx;
    final dispTop = p1.dy < p2.dy ? p1.dy : p2.dy;
    final dispBottom = p1.dy > p2.dy ? p1.dy : p2.dy;

    return Rect.fromLTRB(dispLeft, dispTop, dispRight, dispBottom);
  }
}

