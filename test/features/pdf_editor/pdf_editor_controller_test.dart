import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ged/features/pdf_editor/domain/models/editor_element.dart';
import 'package:ged/features/pdf_editor/domain/utils/pdf_coordinate_converter.dart';
import 'package:ged/features/pdf_editor/presentation/providers/pdf_editor_controller.dart';
import 'package:ged/features/pdf_editor/presentation/widgets/alignment_guides.dart';

void main() {
  test('coordinate converter converts screen offsets and PDF rects accurately',
      () {
    final point = PdfCoordinateConverter.screenToDisplayPoints(
      localPosition: const Offset(150, 200),
      pageRectSize: const Size(300, 400),
      pageWidthPt: 600,
      pageHeightPt: 800,
    );
    expect(point.dx, 300);
    expect(point.dy, 400);

    final pdfRect = PdfCoordinateConverter.displayRectToPdfRect(
      displayRect: const Rect.fromLTWH(50, 100, 120, 40),
      unrotatedPageWidth: 600,
      unrotatedPageHeight: 800,
      rotationQuarterTurns: 0,
    );
    expect(pdfRect.left, 50);
    // Stored in Rect.fromLTWH: .top holds PDF bottom (800 - 100 - 40 = 660)
    expect(pdfRect.top, 660);
    expect(pdfRect.width, 120);
    expect(pdfRect.height, 40);
  });

  test('editor controller supports text, signature, date, checkmark, undo and redo',
      () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(pdfEditorControllerProvider.notifier);

    const textEl = EditorElement(
      id: 't1',
      pageIndex: 0,
      x: 40,
      y: 60,
      width: 120,
      height: 30,
      type: EditorElementType.text,
      text: 'Hello GED',
    );
    const sigEl = EditorElement(
      id: 's1',
      pageIndex: 0,
      x: 50,
      y: 200,
      width: 180,
      height: 70,
      type: EditorElementType.drawnSignature,
      imagePath: '/sig.png',
    );
    const dateEl = EditorElement(
      id: 'd1',
      pageIndex: 1,
      x: 80,
      y: 90,
      width: 130,
      height: 28,
      type: EditorElementType.date,
      text: 'Dec 21, 2026',
    );
    const checkEl = EditorElement(
      id: 'c1',
      pageIndex: 1,
      x: 200,
      y: 300,
      width: 32,
      height: 32,
      type: EditorElementType.checkmark,
    );

    controller.addElement(textEl);
    controller.addElement(sigEl);
    controller.addElement(dateEl);
    controller.addElement(checkEl);

    var state = container.read(pdfEditorControllerProvider);
    expect(state.elements, hasLength(4));
    expect(state.elementsForPage(0), hasLength(2));
    expect(state.elementsForPage(1), hasLength(2));
    expect(state.canUndo, isTrue);
    expect(state.canRedo, isFalse);

    // Move text element with gesture history batching
    controller.beginGesture();
    controller.updateElement(textEl.copyWith(x: 100, y: 120), recordHistory: false);
    state = container.read(pdfEditorControllerProvider);
    expect(state.elements.first.x, 100);

    // Undo move
    controller.undo();
    state = container.read(pdfEditorControllerProvider);
    expect(state.elements.first.x, 40);
    expect(state.canRedo, isTrue);

    // Redo move
    controller.redo();
    state = container.read(pdfEditorControllerProvider);
    expect(state.elements.first.x, 100);

    // Delete element and undo delete
    controller.deleteElement('c1');
    expect(container.read(pdfEditorControllerProvider).elements, hasLength(3));
    controller.undo();
    expect(container.read(pdfEditorControllerProvider).elements, hasLength(4));

    // Mark saved clears unsaved flag
    controller.markSaved();
    expect(container.read(pdfEditorControllerProvider).hasUnsavedChanges, isFalse);
  });

  test('supports sticky tool mode, duplicate, nudge, style update, JSON roundtrip, and alignment guides',
      () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(pdfEditorControllerProvider.notifier);

    // Sticky tool stays active after adding an element
    controller.selectTool(EditorElementType.text);
    const original = EditorElement(
      id: 't1',
      pageIndex: 0,
      x: 100,
      y: 120,
      width: 140,
      height: 36,
      type: EditorElementType.text,
      text: 'Notes',
    );
    controller.addElement(original);
    expect(
      container.read(pdfEditorControllerProvider).activeTool,
      EditorElementType.text,
    );

    // Tapping active tool toggles it off
    controller.selectTool(EditorElementType.text);
    expect(container.read(pdfEditorControllerProvider).activeTool, isNull);

    // Duplicate creates an independent offset copy
    controller.duplicateElement('t1', idGenerator: () => 't1-copy');
    var state = container.read(pdfEditorControllerProvider);
    expect(state.elements, hasLength(2));
    expect(state.selectedElementId, 't1-copy');
    expect(state.selectedElement!.x, 114);
    expect(state.selectedElement!.y, 134);

    // Nudge and live style update only affect selected duplicate
    controller.nudgeSelected(dx: 6, dy: -4);
    controller.updateSelectedStyle(fontSize: 22, colorValue: 0xFF245C48);
    state = container.read(pdfEditorControllerProvider);
    expect(state.selectedElement!.x, 120);
    expect(state.selectedElement!.y, 130);
    expect(state.selectedElement!.fontSize, 22);
    expect(state.selectedElement!.colorValue, 0xFF245C48);
    expect(state.elements.first.fontSize, 16);

    // JSON round-trip preserves all fields for re-editing
    final encoded = EditorElement.encodeList(state.elements);
    final decoded = EditorElement.decodeList(encoded);
    expect(decoded, hasLength(2));
    expect(decoded[1].id, 't1-copy');
    expect(decoded[1].fontSize, 22);

    // Alignment guide snaps to sibling left edge within threshold
    final (snapped, guides) = AlignmentGuideCalculator.snapElement(
      moving: decoded[1].copyWith(x: 103, y: 200),
      others: [decoded[0]],
      pageWidthPt: 595,
      pageHeightPt: 842,
    );
    expect(snapped.x, 100);
    expect(guides.verticalLines, contains(100));
  });
}

