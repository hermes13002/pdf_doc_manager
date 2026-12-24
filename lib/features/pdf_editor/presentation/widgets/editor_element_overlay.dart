import 'dart:io';

import 'package:flutter/material.dart';

import '../../domain/models/editor_element.dart';
import '../../domain/utils/pdf_coordinate_converter.dart';
import 'alignment_guides.dart';

enum _Corner { topLeft, topRight, bottomLeft, bottomRight }

/// Interactive overlay rendered at an element's exact PDF coordinates inside
/// `pdfrx`'s `pageOverlaysBuilder`.
///
/// Features generous 4-corner resize handles, smooth local drag/resize state,
/// and directional alignment guide callbacks. Delete lives in the contextual
/// action bar so corners remain unobstructed.
class EditorElementOverlay extends StatefulWidget {
  const EditorElementOverlay({
    required this.element,
    required this.selected,
    required this.siblingElements,
    required this.pageRectSize,
    required this.pageWidthPt,
    required this.pageHeightPt,
    required this.onSelect,
    required this.onDoubleTap,
    required this.onDragStart,
    required this.onInteractionChanged,
    required this.onAlignmentGuidesChanged,
    required this.onUpdate,
    super.key,
  });

  final EditorElement element;
  final bool selected;
  final List<EditorElement> siblingElements;
  final Size pageRectSize;
  final double pageWidthPt;
  final double pageHeightPt;
  final VoidCallback onSelect;
  final VoidCallback onDoubleTap;
  final VoidCallback onDragStart;
  final ValueChanged<bool> onInteractionChanged;
  final ValueChanged<AlignmentGuides> onAlignmentGuidesChanged;
  final ValueChanged<EditorElement> onUpdate;

  @override
  State<EditorElementOverlay> createState() => _EditorElementOverlayState();
}

class _EditorElementOverlayState extends State<EditorElementOverlay> {
  static const double _handleTouchSize = 40.0;
  static const double _handleVisualSize = 20.0;
  static const double _minElementPt = 20.0;

  EditorElement? _draft;
  bool _isDragging = false;
  _Corner? _resizingCorner;

  EditorElement get _active => _draft ?? widget.element;

  void _startMove() {
    if (_isDragging || _resizingCorner != null) {
      return;
    }
    _isDragging = true;
    _draft = widget.element;
    widget.onSelect();
    widget.onDragStart();
    widget.onInteractionChanged(true);
  }

  void _updateMove(Offset delta) {
    final current = _active;
    final deltaPt = PdfCoordinateConverter.screenDeltaToDisplayDelta(
      delta: delta,
      pageRectSize: widget.pageRectSize,
      pageWidthPt: widget.pageWidthPt,
      pageHeightPt: widget.pageHeightPt,
    );
    final rawMoved = current.copyWith(
      x: current.x + deltaPt.dx,
      y: current.y + deltaPt.dy,
    );

    final (snapped, guides) = AlignmentGuideCalculator.snapElement(
      moving: rawMoved,
      others: widget.siblingElements,
      pageWidthPt: widget.pageWidthPt,
      pageHeightPt: widget.pageHeightPt,
    );

    widget.onAlignmentGuidesChanged(guides);
    setState(() {
      _draft = snapped;
    });
  }

  void _endMove() {
    if (!_isDragging) {
      return;
    }
    _isDragging = false;
    final finalElement = _draft;
    _draft = null;
    widget.onAlignmentGuidesChanged(AlignmentGuides.empty);
    widget.onInteractionChanged(false);
    if (finalElement != null) {
      widget.onUpdate(finalElement);
    }
  }

  void _startResize(_Corner corner) {
    if (_resizingCorner != null) {
      return;
    }
    _resizingCorner = corner;
    _draft = widget.element;
    widget.onDragStart();
    widget.onInteractionChanged(true);
  }

  void _updateResize(Offset delta) {
    final corner = _resizingCorner;
    if (corner == null) {
      return;
    }
    final current = _active;
    final deltaPt = PdfCoordinateConverter.screenDeltaToDisplayDelta(
      delta: delta,
      pageRectSize: widget.pageRectSize,
      pageWidthPt: widget.pageWidthPt,
      pageHeightPt: widget.pageHeightPt,
    );

    var x = current.x;
    var y = current.y;
    var w = current.width;
    var h = current.height;

    switch (corner) {
      case _Corner.topLeft:
        final nextW = (w - deltaPt.dx).clamp(_minElementPt, widget.pageWidthPt);
        final nextH = (h - deltaPt.dy).clamp(_minElementPt, widget.pageHeightPt);
        x = x + (w - nextW);
        y = y + (h - nextH);
        w = nextW;
        h = nextH;
      case _Corner.topRight:
        w = (w + deltaPt.dx).clamp(_minElementPt, widget.pageWidthPt);
        final nextH = (h - deltaPt.dy).clamp(_minElementPt, widget.pageHeightPt);
        y = y + (h - nextH);
        h = nextH;
      case _Corner.bottomLeft:
        final nextW = (w - deltaPt.dx).clamp(_minElementPt, widget.pageWidthPt);
        x = x + (w - nextW);
        w = nextW;
        h = (h + deltaPt.dy).clamp(_minElementPt, widget.pageHeightPt);
      case _Corner.bottomRight:
        w = (w + deltaPt.dx).clamp(_minElementPt, widget.pageWidthPt);
        h = (h + deltaPt.dy).clamp(_minElementPt, widget.pageHeightPt);
    }

    setState(() {
      _draft = current
          .copyWith(x: x, y: y, width: w, height: h)
          .clampToPage(
            pageWidth: widget.pageWidthPt,
            pageHeight: widget.pageHeightPt,
            minSize: _minElementPt,
          );
    });
  }

  void _endResize() {
    if (_resizingCorner == null) {
      return;
    }
    _resizingCorner = null;
    final finalElement = _draft;
    _draft = null;
    widget.onInteractionChanged(false);
    if (finalElement != null) {
      widget.onUpdate(finalElement);
    }
  }

  Widget _buildCornerHandle(_Corner corner, ColorScheme colorScheme) {
    const offset = -(_handleTouchSize / 2);

    return Positioned(
      left: (corner == _Corner.topLeft || corner == _Corner.bottomLeft)
          ? offset
          : null,
      right: (corner == _Corner.topRight || corner == _Corner.bottomRight)
          ? offset
          : null,
      top: (corner == _Corner.topLeft || corner == _Corner.topRight)
          ? offset
          : null,
      bottom: (corner == _Corner.bottomLeft || corner == _Corner.bottomRight)
          ? offset
          : null,
      width: _handleTouchSize,
      height: _handleTouchSize,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _startResize(corner),
        onPointerMove: (event) {
          if (_resizingCorner == corner) {
            _updateResize(event.delta);
          }
        },
        onPointerUp: (_) => _endResize(),
        onPointerCancel: (_) => _endResize(),
        child: Center(
          child: Container(
            width: _handleVisualSize,
            height: _handleVisualSize,
            decoration: BoxDecoration(
              color: colorScheme.primary,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final scaleX = widget.pageRectSize.width / widget.pageWidthPt;
    final scaleY = widget.pageRectSize.height / widget.pageHeightPt;
    final el = _active;

    final left = el.x * scaleX;
    final top = el.y * scaleY;
    final width = (el.width * scaleX).clamp(24.0, widget.pageRectSize.width);
    final height = (el.height * scaleY).clamp(24.0, widget.pageRectSize.height);

    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (_) {
                if (widget.selected) {
                  _startMove();
                }
              },
              onPointerMove: (event) {
                if (_isDragging) {
                  _updateMove(event.delta);
                }
              },
              onPointerUp: (_) => _endMove(),
              onPointerCancel: (_) => _endMove(),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onSelect,
                onDoubleTap: widget.onDoubleTap,
                child: Container(
                  decoration: BoxDecoration(
                    border: widget.selected
                        ? Border.all(color: colorScheme.primary, width: 1.8)
                        : Border.all(color: Colors.transparent, width: 1),
                    color: widget.selected
                        ? colorScheme.primary.withValues(alpha: 0.08)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: _ElementVisualContent(
                    element: el,
                    scaleY: scaleY,
                  ),
                ),
              ),
            ),
          ),
          if (widget.selected) ...[
            _buildCornerHandle(_Corner.topLeft, colorScheme),
            _buildCornerHandle(_Corner.topRight, colorScheme),
            _buildCornerHandle(_Corner.bottomLeft, colorScheme),
            _buildCornerHandle(_Corner.bottomRight, colorScheme),
          ],
        ],
      ),
    );
  }
}

class _ElementVisualContent extends StatelessWidget {
  const _ElementVisualContent({
    required this.element,
    required this.scaleY,
  });

  final EditorElement element;
  final double scaleY;

  @override
  Widget build(BuildContext context) {
    final color = Color(element.colorValue);

    switch (element.type) {
      case EditorElementType.text:
      case EditorElementType.date:
        return Align(
          alignment: Alignment.topLeft,
          child: Text(
            element.text ?? '',
            style: TextStyle(
              color: color,
              fontSize: (element.fontSize * scaleY).clamp(8.0, 72.0),
              height: 1.25,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.fade,
          ),
        );
      case EditorElementType.checkmark:
        return CustomPaint(
          painter: _CheckmarkPainter(color: color),
          size: Size.infinite,
        );
      case EditorElementType.radioMark:
        return CustomPaint(
          painter: _RadioMarkPainter(color: color),
          size: Size.infinite,
        );
      case EditorElementType.drawnSignature:
      case EditorElementType.importedSignature:
        final path = element.imagePath;
        if (path == null) {
          return const SizedBox.shrink();
        }
        return Image.file(
          File(path),
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const Icon(
            Icons.broken_image_outlined,
            size: 20,
          ),
        );
    }
  }
}

class _CheckmarkPainter extends CustomPainter {
  const _CheckmarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth =
        (size.width < size.height ? size.width : size.height) * 0.12;
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth.clamp(1.8, 8.0)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.16, size.height * 0.52)
      ..lineTo(size.width * 0.40, size.height * 0.78)
      ..lineTo(size.width * 0.85, size.height * 0.22);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CheckmarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _RadioMarkPainter extends CustomPainter {
  const _RadioMarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = (size.width < size.height ? size.width : size.height) * 0.30;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), radius, paint);
  }

  @override
  bool shouldRepaint(covariant _RadioMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
