import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/id_generator.dart';
import '../../domain/models/editor_element.dart';

/// Immutable editing session state supporting undo/redo history and sticky tools.
@immutable
class PdfEditorState {
  const PdfEditorState({
    this.elements = const [],
    this.selectedElementId,
    this.activeTool,
    this.undoStack = const [],
    this.redoStack = const [],
    this.hasUnsavedChanges = false,
    this.isSaving = false,
    this.isHydrated = false,
  });

  final List<EditorElement> elements;
  final String? selectedElementId;
  final EditorElementType? activeTool;
  final List<List<EditorElement>> undoStack;
  final List<List<EditorElement>> redoStack;
  final bool hasUnsavedChanges;
  final bool isSaving;
  final bool isHydrated;

  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;

  EditorElement? get selectedElement {
    final id = selectedElementId;
    if (id == null) {
      return null;
    }
    for (final element in elements) {
      if (element.id == id) {
        return element;
      }
    }
    return null;
  }

  List<EditorElement> elementsForPage(int pageIndex) {
    return elements.where((e) => e.pageIndex == pageIndex).toList();
  }

  PdfEditorState copyWith({
    List<EditorElement>? elements,
    String? selectedElementId,
    bool clearSelection = false,
    EditorElementType? activeTool,
    bool clearActiveTool = false,
    List<List<EditorElement>>? undoStack,
    List<List<EditorElement>>? redoStack,
    bool? hasUnsavedChanges,
    bool? isSaving,
    bool? isHydrated,
  }) {
    return PdfEditorState(
      elements: elements ?? this.elements,
      selectedElementId:
          clearSelection ? null : (selectedElementId ?? this.selectedElementId),
      activeTool: clearActiveTool ? null : (activeTool ?? this.activeTool),
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
      hasUnsavedChanges: hasUnsavedChanges ?? this.hasUnsavedChanges,
      isSaving: isSaving ?? this.isSaving,
      isHydrated: isHydrated ?? this.isHydrated,
    );
  }
}

/// Manages editing elements, sticky tool mode, and undo/redo history for the
/// active PDF editor session.
class PdfEditorController extends Notifier<PdfEditorState> {
  static const int _maxHistoryLength = 50;

  @override
  PdfEditorState build() => const PdfEditorState();

  void reset() {
    state = const PdfEditorState();
  }

  /// Hydrates previously saved editable elements when reopening an edited PDF.
  void loadElements(List<EditorElement> savedElements) {
    if (state.isHydrated) {
      return;
    }
    state = PdfEditorState(
      elements: List<EditorElement>.from(savedElements),
      isHydrated: true,
    );
  }

  /// Toggles or switches the active placement tool.
  ///
  /// The tool stays active after each placement until explicitly toggled off,
  /// switched, or cleared via **Done**.
  void selectTool(EditorElementType? tool) {
    if (tool != null && state.activeTool == tool) {
      state = state.copyWith(clearActiveTool: true);
      return;
    }
    state = state.copyWith(
      activeTool: tool,
      clearActiveTool: tool == null,
      clearSelection: tool != null,
    );
  }

  void selectElement(String? id) {
    state = state.copyWith(
      selectedElementId: id,
      clearSelection: id == null,
    );
  }

  /// Adds an element while keeping [activeTool] sticky so users can place
  /// multiple items in a row without re-tapping the toolbar button.
  void addElement(EditorElement element, {bool keepToolActive = true}) {
    final nextUndo = _pushSnapshot(state.undoStack, state.elements);
    state = state.copyWith(
      elements: [...state.elements, element],
      selectedElementId: element.id,
      clearActiveTool: !keepToolActive,
      undoStack: nextUndo,
      redoStack: const [],
      hasUnsavedChanges: true,
    );
  }

  /// Duplicates [id] as an independent element offset slightly from the original.
  void duplicateElement(
    String id, {
    double pageWidth = 595.0,
    double pageHeight = 842.0,
    String Function()? idGenerator,
  }) {
    final sourceIndex = state.elements.indexWhere((e) => e.id == id);
    if (sourceIndex == -1) {
      return;
    }
    final source = state.elements[sourceIndex];
    final nextId = (idGenerator ?? IdGenerator.next)();
    final copy = source
        .copyWith(
          id: nextId,
          x: source.x + 14,
          y: source.y + 14,
        )
        .clampToPage(pageWidth: pageWidth, pageHeight: pageHeight);

    addElement(copy, keepToolActive: false);
  }

  /// Nudges the selected element by [dx] / [dy] PDF points.
  void nudgeSelected({
    required double dx,
    required double dy,
    double pageWidth = 595.0,
    double pageHeight = 842.0,
  }) {
    final selected = state.selectedElement;
    if (selected == null) {
      return;
    }
    updateElement(
      selected
          .copyWith(x: selected.x + dx, y: selected.y + dy)
          .clampToPage(pageWidth: pageWidth, pageHeight: pageHeight),
    );
  }

  /// Updates font size and/or color on the currently selected text/date element.
  void updateSelectedStyle({
    double? fontSize,
    int? colorValue,
  }) {
    final selected = state.selectedElement;
    if (selected == null) {
      return;
    }
    updateElement(
      selected.copyWith(
        fontSize: fontSize?.clamp(10.0, 48.0),
        colorValue: colorValue,
      ),
    );
  }

  /// Snapshots the current elements list before a continuous drag/resize gesture.
  void beginGesture() {
    final nextUndo = _pushSnapshot(state.undoStack, state.elements);
    state = state.copyWith(
      undoStack: nextUndo,
      redoStack: const [],
    );
  }

  void updateElement(EditorElement updated, {bool recordHistory = true}) {
    final index = state.elements.indexWhere((e) => e.id == updated.id);
    if (index == -1) {
      return;
    }
    final nextElements = [...state.elements];
    nextElements[index] = updated;

    state = state.copyWith(
      elements: nextElements,
      undoStack: recordHistory
          ? _pushSnapshot(state.undoStack, state.elements)
          : state.undoStack,
      redoStack: recordHistory ? const [] : state.redoStack,
      hasUnsavedChanges: true,
    );
  }

  void deleteElement(String id) {
    if (!state.elements.any((e) => e.id == id)) {
      return;
    }
    final nextUndo = _pushSnapshot(state.undoStack, state.elements);
    final nextElements = state.elements.where((e) => e.id != id).toList();
    state = state.copyWith(
      elements: nextElements,
      clearSelection: state.selectedElementId == id,
      undoStack: nextUndo,
      redoStack: const [],
      hasUnsavedChanges: true,
    );
  }

  void deleteSelected() {
    final id = state.selectedElementId;
    if (id != null) {
      deleteElement(id);
    }
  }

  void undo() {
    if (!state.canUndo) {
      return;
    }
    final nextUndo = [...state.undoStack];
    final previousElements = nextUndo.removeLast();
    final nextRedo = _pushSnapshot(state.redoStack, state.elements);

    state = state.copyWith(
      elements: previousElements,
      clearSelection: true,
      undoStack: nextUndo,
      redoStack: nextRedo,
      hasUnsavedChanges: nextUndo.isNotEmpty || previousElements.isNotEmpty,
    );
  }

  void redo() {
    if (!state.canRedo) {
      return;
    }
    final nextRedo = [...state.redoStack];
    final restoredElements = nextRedo.removeLast();
    final nextUndo = _pushSnapshot(state.undoStack, state.elements);

    state = state.copyWith(
      elements: restoredElements,
      clearSelection: true,
      undoStack: nextUndo,
      redoStack: nextRedo,
      hasUnsavedChanges: true,
    );
  }

  void setSaving(bool saving) {
    state = state.copyWith(isSaving: saving);
  }

  void markSaved() {
    state = state.copyWith(
      hasUnsavedChanges: false,
      isSaving: false,
    );
  }

  List<List<EditorElement>> _pushSnapshot(
    List<List<EditorElement>> stack,
    List<EditorElement> snapshot,
  ) {
    final copy = [...stack, List<EditorElement>.unmodifiable(snapshot)];
    if (copy.length > _maxHistoryLength) {
      copy.removeAt(0);
    }
    return copy;
  }
}

final pdfEditorControllerProvider =
    NotifierProvider.autoDispose<PdfEditorController, PdfEditorState>(
  PdfEditorController.new,
);
