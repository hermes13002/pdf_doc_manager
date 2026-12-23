import 'package:flutter/material.dart';

import '../../domain/models/editor_element.dart';

/// Active vertical/horizontal alignment guide coordinates in PDF page points.
class AlignmentGuides {
  const AlignmentGuides({
    this.verticalLines = const [],
    this.horizontalLines = const [],
  });

  static const AlignmentGuides empty = AlignmentGuides();

  /// X positions (PDF points) where vertical guide lines should be drawn.
  final List<double> verticalLines;

  /// Y positions (PDF points) where horizontal guide lines should be drawn.
  final List<double> horizontalLines;

  bool get isEmpty => verticalLines.isEmpty && horizontalLines.isEmpty;
}

/// Computes automatic directional snap lines against page center and sibling
/// elements on the same page.
abstract final class AlignmentGuideCalculator {
  static const double snapThresholdPt = 6.0;

  static (EditorElement snapped, AlignmentGuides guides) snapElement({
    required EditorElement moving,
    required List<EditorElement> others,
    required double pageWidthPt,
    required double pageHeightPt,
  }) {
    final targetXs = <double>[pageWidthPt / 2];
    final targetYs = <double>[pageHeightPt / 2];

    for (final other in others) {
      if (other.id == moving.id || other.pageIndex != moving.pageIndex) {
        continue;
      }
      targetXs
        ..add(other.x)
        ..add(other.x + other.width / 2)
        ..add(other.x + other.width);
      targetYs
        ..add(other.y)
        ..add(other.y + other.height / 2)
        ..add(other.y + other.height);
    }

    var nextX = moving.x;
    var nextY = moving.y;
    final verticalLines = <double>[];
    final horizontalLines = <double>[];

    double? bestDx;
    double? bestVx;
    for (final movingAnchor in [
      moving.x,
      moving.x + moving.width / 2,
      moving.x + moving.width,
    ]) {
      for (final targetX in targetXs) {
        final dx = targetX - movingAnchor;
        if (dx.abs() <= snapThresholdPt &&
            (bestDx == null || dx.abs() < bestDx.abs())) {
          bestDx = dx;
          bestVx = targetX;
        }
      }
    }
    if (bestDx != null && bestVx != null) {
      nextX += bestDx;
      verticalLines.add(bestVx);
    }

    double? bestDy;
    double? bestHy;
    for (final movingAnchor in [
      moving.y,
      moving.y + moving.height / 2,
      moving.y + moving.height,
    ]) {
      for (final targetY in targetYs) {
        final dy = targetY - movingAnchor;
        if (dy.abs() <= snapThresholdPt &&
            (bestDy == null || dy.abs() < bestDy.abs())) {
          bestDy = dy;
          bestHy = targetY;
        }
      }
    }
    if (bestDy != null && bestHy != null) {
      nextY += bestDy;
      horizontalLines.add(bestHy);
    }

    final snapped = moving
        .copyWith(x: nextX, y: nextY)
        .clampToPage(pageWidth: pageWidthPt, pageHeight: pageHeightPt);

    return (
      snapped,
      AlignmentGuides(
        verticalLines: verticalLines,
        horizontalLines: horizontalLines,
      ),
    );
  }
}

/// Paints subtle sage/forest alignment guide lines over a PDF page during drag.
class AlignmentGuidesOverlay extends StatelessWidget {
  const AlignmentGuidesOverlay({
    required this.guides,
    required this.pageRectSize,
    required this.pageWidthPt,
    required this.pageHeightPt,
    required this.color,
    super.key,
  });

  final AlignmentGuides guides;
  final Size pageRectSize;
  final double pageWidthPt;
  final double pageHeightPt;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (guides.isEmpty) {
      return const SizedBox.shrink();
    }
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _AlignmentGuidesPainter(
            guides: guides,
            scaleX: pageRectSize.width / pageWidthPt,
            scaleY: pageRectSize.height / pageHeightPt,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _AlignmentGuidesPainter extends CustomPainter {
  const _AlignmentGuidesPainter({
    required this.guides,
    required this.scaleX,
    required this.scaleY,
    required this.color,
  });

  final AlignmentGuides guides;
  final double scaleX;
  final double scaleY;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    for (final xPt in guides.verticalLines) {
      final x = xPt * scaleX;
      _drawDashedLine(canvas, Offset(x, 0), Offset(x, size.height), paint);
    }
    for (final yPt in guides.horizontalLines) {
      final y = yPt * scaleY;
      _drawDashedLine(canvas, Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dash = 6.0;
    const gap = 4.0;
    final total = (end - start).distance;
    if (total <= 0) {
      return;
    }
    final dir = (end - start) / total;
    var d = 0.0;
    while (d < total) {
      final segEnd = (d + dash < total) ? d + dash : total;
      canvas.drawLine(start + dir * d, start + dir * segEnd, paint);
      d += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _AlignmentGuidesPainter oldDelegate) =>
      oldDelegate.guides != guides ||
      oldDelegate.scaleX != scaleX ||
      oldDelegate.scaleY != scaleY ||
      oldDelegate.color != color;
}
