import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/id_generator.dart';
import '../../../pdf_editor/domain/models/editor_element.dart';
import '../../../pdf_editor/presentation/providers/pdf_editor_controller.dart';
import '../../../personal_profile/domain/models/user_profile.dart';
import '../../../personal_profile/domain/services/autofill_matcher.dart';
import '../../../signatures/domain/models/saved_signature.dart';
import '../../data/engines/digital_layout_detector.dart';
import '../../data/engines/native_acroform_detector.dart';
import '../../data/engines/ocr_form_detector.dart';
import '../../domain/models/detected_form_field.dart';
import '../../domain/services/form_detection_engine.dart';

final formDetectionEngineProvider = Provider<FormDetectionEngine>((ref) {
  return FormDetectionEngine(
    detectors: [
      NativeAcroFormDetector(),
      DigitalLayoutDetector(),
      OcrFormDetector(),
    ],
  );
});

/// Quiet background form scan used by `PdfViewerScreen` to show a subtle
/// "Form detected — Fill guided" pill when interactive fields are present.
final detectedFormPreviewProvider =
    FutureProvider.autoDispose.family<List<DetectedFormField>, String>(
  (ref, filePath) async {
    return ref.watch(formDetectionEngineProvider).scanDocument(filePath);
  },
);

/// One candidate suggestion presented in the Autofill Review sheet.
@immutable
class AutofillReviewItem {
  const AutofillReviewItem({
    required this.field,
    required this.suggestion,
    this.selected = true,
  });

  final DetectedFormField field;
  final AutofillSuggestion suggestion;
  final bool selected;

  AutofillReviewItem copyWith({bool? selected}) {
    return AutofillReviewItem(
      field: field,
      suggestion: suggestion,
      selected: selected ?? this.selected,
    );
  }
}

/// Manages detected form fields, guided mode navigation, skip flags, and
/// synchronization with [PdfEditorController] (single source of truth for values).
class SmartFormController extends Notifier<FormSessionState> {
  @override
  FormSessionState build() => const FormSessionState();

  void reset() {
    state = const FormSessionState();
  }

  /// Hydrates a saved session from Drift if present, otherwise runs the
  /// offline detection engine quietly in the background.
  Future<void> hydrateOrScan({
    required String filePath,
    required String? savedSessionJson,
    bool autoEnterGuidedIfFound = false,
  }) async {
    if (state.isScanning) {
      return;
    }

    final restored = FormSessionState.tryDecode(savedSessionJson);
    if (restored != null) {
      final firstId = restored.activeFieldId ??
          (restored.fields.isNotEmpty ? restored.fields.first.id : null);
      state = restored.copyWith(
        activeFieldId: firstId,
        isGuidedMode: autoEnterGuidedIfFound && restored.hasFields,
      );
      return;
    }

    await scanDocument(
      filePath,
      autoEnterGuidedIfFound: autoEnterGuidedIfFound,
    );
  }

  Future<void> scanDocument(
    String filePath, {
    bool autoEnterGuidedIfFound = false,
  }) async {
    if (state.isScanning) {
      return;
    }

    state = state.copyWith(
      isScanning: true,
      clearScanError: true,
    );

    try {
      final fields =
          await ref.read(formDetectionEngineProvider).scanDocument(filePath);
      if (!ref.mounted) {
        return;
      }
      final existingById = {for (final f in state.fields) f.id: f};
      final merged = [
        for (final field in fields)
          existingById.containsKey(field.id)
              ? field.copyWith(
                  linkedElementId: existingById[field.id]!.linkedElementId,
                  isSkipped: existingById[field.id]!.isSkipped,
                )
              : field,
      ];

      state = FormSessionState(
        fields: merged,
        activeFieldId: merged.isNotEmpty ? merged.first.id : null,
        isGuidedMode:
            (state.isGuidedMode || autoEnterGuidedIfFound) && merged.isNotEmpty,
        isScanning: false,
        hasScanned: true,
        lastScannedAt: DateTime.now(),
      );
    } catch (_) {
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(
        isScanning: false,
        hasScanned: true,
        scanError: 'Could not scan this PDF for form fields.',
      );
    }
  }

  void setGuidedMode(bool enabled) {
    if (enabled && state.fields.isEmpty) {
      return;
    }
    String? nextActive = state.activeFieldId;
    if (enabled && nextActive == null && state.fields.isNotEmpty) {
      final elements = ref.read(pdfEditorControllerProvider).elements;
      final firstPending = state.fields.firstWhere(
        (f) => f.resolveStatus(elements) == FormFieldStatus.pending,
        orElse: () => state.fields.first,
      );
      nextActive = firstPending.id;
    }
    state = state.copyWith(
      isGuidedMode: enabled,
      activeFieldId: nextActive,
    );
  }

  void setActiveField(String fieldId) {
    if (!state.fields.any((f) => f.id == fieldId)) {
      return;
    }
    state = state.copyWith(
      activeFieldId: fieldId,
      isGuidedMode: true,
    );
  }

  void goToNextField({bool preferIncomplete = false}) {
    if (state.fields.isEmpty) {
      return;
    }
    final currentIdx = state.activeFieldIndex;
    if (preferIncomplete) {
      final elements = ref.read(pdfEditorControllerProvider).elements;
      for (var offset = 1; offset <= state.fields.length; offset++) {
        final idx = (currentIdx + offset) % state.fields.length;
        final candidate = state.fields[idx];
        if (candidate.resolveStatus(elements) == FormFieldStatus.pending) {
          state = state.copyWith(activeFieldId: candidate.id);
          return;
        }
      }
    }
    final nextIdx = (currentIdx + 1) % state.fields.length;
    state = state.copyWith(activeFieldId: state.fields[nextIdx].id);
  }

  void goToPreviousField() {
    if (state.fields.isEmpty) {
      return;
    }
    final currentIdx = state.activeFieldIndex;
    final prevIdx =
        currentIdx <= 0 ? state.fields.length - 1 : currentIdx - 1;
    state = state.copyWith(activeFieldId: state.fields[prevIdx].id);
  }

  void skipField(String fieldId, {bool advance = true}) {
    _updateField(fieldId, (f) => f.copyWith(isSkipped: true));
    if (advance) {
      goToNextField(preferIncomplete: true);
    }
  }

  void unskipField(String fieldId) {
    _updateField(fieldId, (f) => f.copyWith(isSkipped: false));
  }

  /// Adds a user-created field to the guided checklist on [pageIndex] so missed
  /// blanks can be completed inside Guided Mode without switching workflows.
  DetectedFormField addManualField({
    required int pageIndex,
    required String label,
    required FormFieldType type,
    double pageWidth = 595.0,
    double pageHeight = 842.0,
  }) {
    final trimmed = label.trim().isEmpty ? type.label : label.trim();
    final width = switch (type) {
      FormFieldType.checkbox || FormFieldType.radio => 18.0,
      FormFieldType.signature => 200.0,
      FormFieldType.date => 140.0,
      FormFieldType.text => 220.0,
    };
    final height = switch (type) {
      FormFieldType.checkbox || FormFieldType.radio => 18.0,
      FormFieldType.signature => 56.0,
      FormFieldType.date || FormFieldType.text => 24.0,
    };
    final x = ((pageWidth - width) / 2).clamp(24.0, pageWidth - width);
    final y = (pageHeight * 0.38).clamp(40.0, pageHeight - height - 40);

    final field = DetectedFormField(
      id: 'manual_${IdGenerator.next()}',
      pageIndex: pageIndex,
      x: x,
      y: y,
      width: width,
      height: height,
      type: type,
      label: trimmed,
      source: FormDetectionSource.digitalLayout,
      confidence: FormFieldConfidence.high,
    );

    final nextFields = FormDetectionEngine.sortInReadingOrder([
      ...state.fields,
      field,
    ]);
    state = state.copyWith(
      fields: nextFields,
      activeFieldId: field.id,
      isGuidedMode: true,
      hasScanned: true,
    );
    return field;
  }

  /// Moves or resizes a detected field box and keeps its linked [EditorElement]
  /// aligned to the updated bounds.
  void updateFieldBounds(
    String fieldId, {
    double? dx,
    double? dy,
    double? dWidth,
    double? dHeight,
    double pageWidth = 595.0,
    double pageHeight = 842.0,
  }) {
    final index = state.fields.indexWhere((f) => f.id == fieldId);
    if (index == -1) {
      return;
    }
    final current = state.fields[index];
    final nextW = (current.width + (dWidth ?? 0)).clamp(14.0, pageWidth);
    final nextH = (current.height + (dHeight ?? 0)).clamp(14.0, pageHeight);
    final nextX =
        (current.x + (dx ?? 0)).clamp(0.0, (pageWidth - nextW).clamp(0.0, pageWidth));
    final nextY = (current.y + (dy ?? 0))
        .clamp(0.0, (pageHeight - nextH).clamp(0.0, pageHeight));

    final updated = current.copyWith(
      x: nextX,
      y: nextY,
      width: nextW,
      height: nextH,
    );
    _updateField(fieldId, (_) => updated);

    final editorController = ref.read(pdfEditorControllerProvider.notifier);
    final linked = current.findLinkedElement(
      ref.read(pdfEditorControllerProvider).elements,
    );
    if (linked != null) {
      final isBoxToggle = current.type == FormFieldType.checkbox ||
          current.type == FormFieldType.radio ||
          current.type == FormFieldType.signature;
      final padX = isBoxToggle ? 0.0 : (nextW > 12 ? 3.0 : 1.0);
      final padY = isBoxToggle ? 0.0 : (nextH > 14 ? 2.0 : 0.0);
      editorController.updateElement(
        linked.copyWith(
          x: nextX + padX,
          y: nextY + padY,
          width: (nextW - padX * 2).clamp(12.0, 1000.0),
          height: (nextH - padY * 2).clamp(12.0, 1000.0),
        ),
        recordHistory: false,
      );
    }
  }

  /// Renames a detected field inside the checklist.
  void updateFieldLabel(String fieldId, String newLabel) {
    final trimmed = newLabel.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _updateField(fieldId, (f) => f.copyWith(label: trimmed));
  }

  /// Removes a field from the checklist (does not delete user text unless desired).
  void removeField(String fieldId) {
    final remaining = state.fields.where((f) => f.id != fieldId).toList();
    final nextActive = state.activeFieldId == fieldId
        ? (remaining.isNotEmpty ? remaining.first.id : null)
        : state.activeFieldId;
    state = state.copyWith(
      fields: remaining,
      activeFieldId: nextActive,
      clearActiveField: nextActive == null,
      isGuidedMode: remaining.isNotEmpty && state.isGuidedMode,
    );
  }

  /// Writes a text or date value into the linked [EditorElement], creating it
  /// cleanly inside the detected field bounds if needed.
  void applyTextValue(
    DetectedFormField field,
    String value, {
    bool isDate = false,
  }) {
    final trimmed = value.trim();
    final editorController = ref.read(pdfEditorControllerProvider.notifier);
    final editorElements = ref.read(pdfEditorControllerProvider).elements;
    final existing = field.findLinkedElement(editorElements);

    if (trimmed.isEmpty) {
      if (existing != null) {
        editorController.deleteElement(existing.id);
      }
      _updateField(
        field.id,
        (f) => f.copyWith(clearLinkedElement: true),
      );
      return;
    }

    final fontSize = isDate
        ? (field.height * 0.62).clamp(9.0, 14.0)
        : field.isMultiline
            ? 12.0
            : (field.height * 0.58).clamp(9.0, 14.0);

    if (existing != null) {
      editorController.updateElement(
        existing.copyWith(
          text: trimmed,
          fontSize: fontSize,
          type: isDate ? EditorElementType.date : EditorElementType.text,
        ),
      );
      _updateField(field.id, (f) => f.copyWith(isSkipped: false));
      return;
    }

    final newId = IdGenerator.next();
    final padX = field.width > 12 ? 3.0 : 1.0;
    final padY = field.height > 14 ? 2.0 : 0.0;
    final element = EditorElement(
      id: newId,
      pageIndex: field.pageIndex,
      x: field.x + padX,
      y: field.y + padY,
      width: (field.width - padX * 2).clamp(18.0, 1000.0),
      height: (field.height - padY * 2).clamp(16.0, 1000.0),
      type: isDate ? EditorElementType.date : EditorElementType.text,
      text: trimmed,
      fontSize: fontSize,
      colorValue: AppColors.textPrimary.toARGB32(),
    );

    editorController.addElement(element, keepToolActive: false);
    _updateField(
      field.id,
      (f) => f.copyWith(linkedElementId: newId, isSkipped: false),
    );
  }

  /// Toggles a checkbox field's checkmark element on or off.
  void toggleCheckbox(DetectedFormField field, bool checked) {
    final editorController = ref.read(pdfEditorControllerProvider.notifier);
    final editorElements = ref.read(pdfEditorControllerProvider).elements;
    final existing = field.findLinkedElement(editorElements);

    if (!checked) {
      if (existing != null) {
        editorController.deleteElement(existing.id);
      }
      _updateField(
        field.id,
        (f) => f.copyWith(clearLinkedElement: true, isSkipped: false),
      );
      return;
    }

    if (existing != null) {
      _updateField(field.id, (f) => f.copyWith(isSkipped: false));
      return;
    }

    final newId = IdGenerator.next();
    editorController.addElement(
      EditorElement(
        id: newId,
        pageIndex: field.pageIndex,
        x: field.x,
        y: field.y,
        width: field.width.clamp(12.0, 64.0),
        height: field.height.clamp(12.0, 64.0),
        type: EditorElementType.checkmark,
        colorValue: AppColors.primary.toARGB32(),
      ),
      keepToolActive: false,
    );
    _updateField(
      field.id,
      (f) => f.copyWith(linkedElementId: newId, isSkipped: false),
    );
  }

  /// Selects one radio option and automatically clears sibling options in the
  /// same radio group so only one choice stays marked.
  void selectRadioOption(DetectedFormField selectedOption) {
    final editorController = ref.read(pdfEditorControllerProvider.notifier);
    final editorElements = ref.read(pdfEditorControllerProvider).elements;
    final groupSiblings = state.siblingsInRadioGroup(selectedOption);

    final nextFields = List<DetectedFormField>.from(state.fields);
    for (final sibling in groupSiblings) {
      final siblingIndex = nextFields.indexWhere((f) => f.id == sibling.id);
      if (siblingIndex == -1) {
        continue;
      }
      if (sibling.id == selectedOption.id) {
        final existing = sibling.findLinkedElement(editorElements);
        if (existing == null) {
          final newId = IdGenerator.next();
          editorController.addElement(
            EditorElement(
              id: newId,
              pageIndex: sibling.pageIndex,
              x: sibling.x,
              y: sibling.y,
              width: sibling.width.clamp(12.0, 48.0),
              height: sibling.height.clamp(12.0, 48.0),
              type: EditorElementType.radioMark,
              colorValue: AppColors.primary.toARGB32(),
            ),
            keepToolActive: false,
          );
          nextFields[siblingIndex] = sibling.copyWith(
            linkedElementId: newId,
            isSkipped: false,
          );
        } else {
          nextFields[siblingIndex] = sibling.copyWith(isSkipped: false);
        }
      } else {
        final existing = sibling.findLinkedElement(editorElements);
        if (existing != null) {
          editorController.deleteElement(existing.id);
        }
        nextFields[siblingIndex] = sibling.copyWith(
          clearLinkedElement: true,
          isSkipped: false,
        );
      }
    }

    state = state.copyWith(fields: nextFields);
  }

  /// Places or replaces a signature inside the detected signature field area.
  void applySignature(
    DetectedFormField field, {
    required SavedSignature signature,
    required bool isImported,
  }) {
    final editorController = ref.read(pdfEditorControllerProvider.notifier);
    final editorElements = ref.read(pdfEditorControllerProvider).elements;
    final existing = field.findLinkedElement(editorElements);
    final type = isImported
        ? EditorElementType.importedSignature
        : EditorElementType.drawnSignature;

    if (existing != null) {
      editorController.updateElement(
        existing.copyWith(
          type: type,
          imagePath: signature.imagePath,
        ),
      );
      _updateField(field.id, (f) => f.copyWith(isSkipped: false));
      return;
    }

    final newId = IdGenerator.next();
    editorController.addElement(
      EditorElement(
        id: newId,
        pageIndex: field.pageIndex,
        x: field.x,
        y: field.y,
        width: field.width.clamp(60.0, 400.0),
        height: field.height.clamp(24.0, 180.0),
        type: type,
        imagePath: signature.imagePath,
      ),
      keepToolActive: false,
    );
    _updateField(
      field.id,
      (f) => f.copyWith(linkedElementId: newId, isSkipped: false),
    );
  }

  /// Computes confident autofill matches for all currently unfilled text/date
  /// fields using the user's local [profile].
  List<AutofillReviewItem> buildAutofillSuggestions(UserProfile profile) {
    final elements = ref.read(pdfEditorControllerProvider).elements;
    final items = <AutofillReviewItem>[];

    for (final field in state.fields) {
      if (field.type != FormFieldType.text &&
          field.type != FormFieldType.date) {
        continue;
      }
      if (field.resolveStatus(elements) == FormFieldStatus.completed) {
        continue;
      }
      final suggestion = AutofillMatcher.match(
        profile: profile,
        label: field.label,
        rawFieldName: field.rawFieldName,
        isDateField: field.type == FormFieldType.date,
      );
      if (suggestion != null) {
        items.add(AutofillReviewItem(field: field, suggestion: suggestion));
      }
    }

    return items;
  }

  void applyAutofillItems(List<AutofillReviewItem> approvedItems) {
    for (final item in approvedItems) {
      if (!item.selected) {
        continue;
      }
      applyTextValue(
        item.field,
        item.suggestion.value,
        isDate: item.field.type == FormFieldType.date,
      );
    }
  }

  void _updateField(
    String fieldId,
    DetectedFormField Function(DetectedFormField field) transform,
  ) {
    final index = state.fields.indexWhere((f) => f.id == fieldId);
    if (index == -1) {
      return;
    }
    final nextFields = List<DetectedFormField>.from(state.fields);
    nextFields[index] = transform(nextFields[index]);
    state = state.copyWith(fields: nextFields);
  }
}

final smartFormControllerProvider =
    NotifierProvider.autoDispose<SmartFormController, FormSessionState>(
  SmartFormController.new,
);
