import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/models/saved_signature.dart';
import '../providers/signature_providers.dart';

/// Modal bottom sheet with a smooth CustomPainter signature pad.
///
/// Returns the newly saved [SavedSignature], or `null` if dismissed.
Future<SavedSignature?> showSignatureDrawSheet(BuildContext context) {
  return showModalBottomSheet<SavedSignature>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _SignatureDrawSheet(),
  );
}

class _Stroke {
  _Stroke(this.points);

  final List<Offset> points;
}

class _SignatureDrawSheet extends ConsumerStatefulWidget {
  const _SignatureDrawSheet();

  @override
  ConsumerState<_SignatureDrawSheet> createState() =>
      _SignatureDrawSheetState();
}

class _SignatureDrawSheetState extends ConsumerState<_SignatureDrawSheet> {
  final List<_Stroke> _strokes = [];
  final TextEditingController _labelController =
      TextEditingController(text: 'My signature');
  Size _canvasSize = const Size(320, 180);
  bool _isSaving = false;

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) {
    setState(() {
      _strokes.add(_Stroke([details.localPosition]));
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_strokes.isEmpty) {
      return;
    }
    setState(() {
      _strokes.last.points.add(details.localPosition);
    });
  }

  void _undoLastStroke() {
    if (_strokes.isEmpty) {
      return;
    }
    setState(() {
      _strokes.removeLast();
    });
  }

  void _clearAll() {
    setState(() {
      _strokes.clear();
    });
  }

  Future<Uint8List> _renderSignaturePng() async {
    const pixelRatio = 3.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(pixelRatio, pixelRatio);

    final painter = _SignaturePainter(
      strokes: _strokes,
      strokeColor: AppColors.textPrimary,
    );
    painter.paint(canvas, _canvasSize);

    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (_canvasSize.width * pixelRatio).round().clamp(1, 2400),
      (_canvasSize.height * pixelRatio).round().clamp(1, 1200),
    );
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('Failed to encode signature image.');
      }
      return byteData.buffer.asUint8List();
    } finally {
      image.dispose();
      picture.dispose();
    }
  }

  Future<void> _save() async {
    if (_strokes.isEmpty || _isSaving) {
      return;
    }
    setState(() => _isSaving = true);
    try {
      final pngBytes = await _renderSignaturePng();
      final saved = await ref
          .read(signatureStorageServiceProvider)
          .saveDrawnSignature(
            pngBytes: pngBytes,
            label: _labelController.text.trim(),
          );
      if (mounted) {
        Navigator.of(context).pop(saved);
      }
    } catch (error) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save signature: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.lg,
        AppSpacing.screenPadding,
        AppSpacing.lg + bottomInset,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Draw your signature',
                  style: theme.textTheme.titleLarge,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                tooltip: 'Close',
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Use your finger to sign inside the box below.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _labelController,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Signature name',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppRadius.lgBorder,
              border: Border.all(color: colorScheme.primary, width: 1.4),
            ),
            clipBehavior: Clip.antiAlias,
            child: LayoutBuilder(
              builder: (context, constraints) {
                _canvasSize = Size(constraints.maxWidth, constraints.maxHeight);
                return Stack(
                  children: [
                    // Subtle baseline guide
                    Positioned(
                      left: 24,
                      right: 24,
                      bottom: 42,
                      child: Divider(
                        color: AppColors.border,
                        thickness: 1,
                      ),
                    ),
                    if (_strokes.isEmpty)
                      Center(
                        child: Text(
                          'Sign here',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary.withValues(alpha: 0.55),
                          ),
                        ),
                      ),
                    GestureDetector(
                      onPanStart: _onPanStart,
                      onPanUpdate: _onPanUpdate,
                      child: CustomPaint(
                        size: _canvasSize,
                        painter: _SignaturePainter(
                          strokes: _strokes,
                          strokeColor: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              TextButton.icon(
                onPressed: _strokes.isEmpty ? null : _undoLastStroke,
                icon: const Icon(Icons.undo_rounded, size: 18),
                label: const Text('Undo stroke'),
              ),
              const SizedBox(width: AppSpacing.xs),
              TextButton.icon(
                onPressed: _strokes.isEmpty ? null : _clearAll,
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('Clear'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ElevatedButton.icon(
            onPressed: _strokes.isEmpty || _isSaving ? null : _save,
            icon: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.check_rounded),
            label: Text(_isSaving ? 'Saving...' : 'Save signature'),
          ),
        ],
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  const _SignaturePainter({
    required this.strokes,
    required this.strokeColor,
  });

  final List<_Stroke> strokes;
  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = strokeColor
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.points.isEmpty) {
        continue;
      }
      if (stroke.points.length == 1) {
        canvas.drawCircle(stroke.points.first, 1.8, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
        continue;
      }

      final path = Path()..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (var i = 1; i < stroke.points.length - 1; i++) {
        final current = stroke.points[i];
        final next = stroke.points[i + 1];
        final mid = Offset(
          (current.dx + next.dx) / 2,
          (current.dy + next.dy) / 2,
        );
        path.quadraticBezierTo(current.dx, current.dy, mid.dx, mid.dy);
      }
      final last = stroke.points.last;
      path.lineTo(last.dx, last.dy);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}

