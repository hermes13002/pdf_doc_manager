import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/id_generator.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../documents/domain/models/document_item.dart';
import '../../../documents/domain/repositories/document_repository.dart';
import '../../../documents/presentation/providers/document_providers.dart';
import '../../../pdf_viewer/presentation/providers/pdf_viewer_providers.dart';
import '../../domain/models/editor_element.dart';
import '../../domain/utils/pdf_coordinate_converter.dart';
import '../providers/pdf_editor_controller.dart';
import '../providers/pdf_editor_providers.dart';
import '../widgets/alignment_guides.dart';
import '../widgets/date_element_dialog.dart';
import '../widgets/editor_bottom_toolbar.dart';
import '../widgets/editor_element_overlay.dart';
import '../widgets/editor_selection_bar.dart';
import '../widgets/signature_picker_sheet.dart';
import '../widgets/text_element_dialog.dart';

/// Interactive PDF editor supporting text, drawn/imported signatures, dates,
/// and checkmarks with sticky tools, alignment guides, contextual styling bar,
/// persisted re-editing, undo/redo, and non-destructive PDFium export.
class PdfEditorScreen extends ConsumerWidget {
  const PdfEditorScreen({this.documentId, super.key});

  final String? documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = documentId;
    if (id == null || id.trim().isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit PDF')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.screenPadding),
            child: AppEmptyState(
              icon: Icons.edit_document,
              title: 'No document selected',
              description: 'Open a PDF first to start signing or editing.',
            ),
          ),
        ),
      );
    }

    final documentAsync = ref.watch(viewerDocumentProvider(id));
    return documentAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Loading editor...')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(title: const Text('Edit PDF')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.screenPadding),
            child: AppEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Could not load document',
              description: 'Unable to read this document from your library.',
            ),
          ),
        ),
      ),
      data: (document) {
        if (document == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Edit PDF')),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.screenPadding),
                child: AppEmptyState(
                  icon: Icons.find_in_page_outlined,
                  title: 'Document not found',
                  description:
                      'This document is no longer in your GED library.',
                ),
              ),
            ),
          );
        }

        final fileExistsAsync =
            ref.watch(viewerFileExistsProvider(document.originalFilePath));
        return fileExistsAsync.when(
          loading: () => Scaffold(
            appBar: AppBar(title: Text(document.title)),
            body: const Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => _MissingOriginalScaffold(title: document.title),
          data: (exists) {
            if (!exists) {
              return _MissingOriginalScaffold(title: document.title);
            }
            return _ActivePdfEditor(document: document);
          },
        );
      },
    );
  }
}

class _MissingOriginalScaffold extends StatelessWidget {
  const _MissingOriginalScaffold({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.screenPadding),
          child: AppEmptyState(
            icon: Icons.broken_image_outlined,
            title: 'Original PDF is missing',
            description:
                'The original PDF file could not be found on this device.',
          ),
        ),
      ),
    );
  }
}

class _ActivePdfEditor extends ConsumerStatefulWidget {
  const _ActivePdfEditor({required this.document});

  final DocumentItem document;

  @override
  ConsumerState<_ActivePdfEditor> createState() => _ActivePdfEditorState();
}

class _ActivePdfEditorState extends ConsumerState<_ActivePdfEditor>
    with WidgetsBindingObserver {
  final PdfViewerController _viewerController = PdfViewerController();
  bool _isInteractingWithElement = false;
  int _guidesPageIndex = -1;
  AlignmentGuides _activeGuides = AlignmentGuides.empty;
  double _lastPageWidthPt = 595.0;
  double _lastPageHeightPt = 842.0;

  Timer? _autosaveTimer;
  DocumentRepository? _cachedDocumentRepo;
  String? _pendingDraftJson;
  String? _lastSavedDraftJson;
  bool _isAutosaving = false;
  bool _showDraftSavedBadge = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cachedDocumentRepo = ref.read(documentRepositoryProvider);
    _lastSavedDraftJson = widget.document.annotationsJson;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final saved = EditorElement.decodeList(widget.document.annotationsJson);
      ref.read(pdfEditorControllerProvider.notifier).loadElements(saved);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _autosaveTimer?.cancel();
    _flushPendingDraftOnDispose();
    super.dispose();
  }

  void _flushPendingDraftOnDispose() {
    final repo = _cachedDocumentRepo;
    final pending = _pendingDraftJson;
    if (repo == null || pending == null || pending == _lastSavedDraftJson) {
      return;
    }
    _lastSavedDraftJson = pending;
    repo.saveDraftAnnotations(widget.document.id, pending);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _autosaveTimer?.cancel();
      _flushDraftSave(updateUi: false);
    }
  }

  void _scheduleAutosave() {
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(const Duration(milliseconds: 400), () {
      _flushDraftSave(updateUi: true);
    });
  }

  Future<void> _flushDraftSave({required bool updateUi}) async {
    final editorState = ref.read(pdfEditorControllerProvider);
    if (!editorState.isHydrated || editorState.isSaving) {
      return;
    }

    final encoded = EditorElement.encodeList(editorState.elements);
    _pendingDraftJson = encoded;
    if (encoded == _lastSavedDraftJson) {
      return;
    }

    if (updateUi && mounted) {
      setState(() {
        _isAutosaving = true;
      });
    }

    try {
      await ref
          .read(documentRepositoryProvider)
          .saveDraftAnnotations(widget.document.id, encoded);
      _lastSavedDraftJson = encoded;
      ref.invalidate(viewerDocumentProvider(widget.document.id));
      AppLogger.info(
        'Autosaved draft: id=${widget.document.id}, elements=${editorState.elements.length}',
        name: 'GED.Editor',
      );
      if (updateUi && mounted) {
        setState(() {
          _isAutosaving = false;
          _showDraftSavedBadge = true;
        });
      }
    } catch (error, stackTrace) {
      AppLogger.error(
        'Failed to autosave editor draft',
        error: error,
        stackTrace: stackTrace,
        name: 'GED.Editor',
      );
      if (updateUi && mounted) {
        setState(() {
          _isAutosaving = false;
        });
      }
    }
  }

  Future<void> _handleBack() async {
    _autosaveTimer?.cancel();
    final hadChanges = ref.read(pdfEditorControllerProvider).hasUnsavedChanges;
    await _flushDraftSave(updateUi: false);
    if (!mounted) {
      return;
    }
    if (hadChanges) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 2),
          content: Text('Draft saved — you can continue editing anytime.'),
        ),
      );
    }
    context.pop();
  }

  Future<void> _onTapPlaceElement({
    required Offset localPosition,
    required Size pageRectSize,
    required PdfPage page,
  }) async {
    final controller = ref.read(pdfEditorControllerProvider.notifier);
    final activeTool = ref.read(pdfEditorControllerProvider).activeTool;
    if (activeTool == null) {
      controller.selectElement(null);
      return;
    }

    _lastPageWidthPt = page.width;
    _lastPageHeightPt = page.height;

    final point = PdfCoordinateConverter.screenToDisplayPoints(
      localPosition: localPosition,
      pageRectSize: pageRectSize,
      pageWidthPt: page.width,
      pageHeightPt: page.height,
    );
    final pageIndex = page.pageNumber - 1;

    switch (activeTool) {
      case EditorElementType.text:
        final text = await showTextElementDialog(context);
        if (text == null || !mounted) {
          return;
        }
        const fontSize = 16.0;
        final width = (text.length * fontSize * 0.58)
            .clamp(110.0, page.width * 0.80);
        final lineCount = text.split('\n').length;
        final height = (fontSize * 1.45 * lineCount).clamp(32.0, 260.0);
        controller.addElement(
          EditorElement(
            id: IdGenerator.next(),
            pageIndex: pageIndex,
            x: point.dx,
            y: point.dy,
            width: width,
            height: height,
            type: EditorElementType.text,
            text: text,
            fontSize: fontSize,
            colorValue: AppColors.textPrimary.toARGB32(),
          ).clampToPage(pageWidth: page.width, pageHeight: page.height),
        );
      case EditorElementType.date:
        final dateText = await showDateElementDialog(context);
        if (dateText == null || !mounted) {
          return;
        }
        controller.addElement(
          EditorElement(
            id: IdGenerator.next(),
            pageIndex: pageIndex,
            x: point.dx,
            y: point.dy,
            width: 130,
            height: 28,
            type: EditorElementType.date,
            text: dateText,
            fontSize: 14,
            colorValue: AppColors.textPrimary.toARGB32(),
          ).clampToPage(pageWidth: page.width, pageHeight: page.height),
        );
      case EditorElementType.checkmark:
        controller.addElement(
          EditorElement(
            id: IdGenerator.next(),
            pageIndex: pageIndex,
            x: point.dx - 16,
            y: point.dy - 16,
            width: 32,
            height: 32,
            type: EditorElementType.checkmark,
            colorValue: AppColors.primary.toARGB32(),
          ).clampToPage(pageWidth: page.width, pageHeight: page.height),
        );
      case EditorElementType.drawnSignature:
      case EditorElementType.importedSignature:
        await _openSignaturePickerForPage(pageIndex, point, page);
    }
  }

  Future<void> _openSignaturePickerForCurrentPage() async {
    final picked = await showSignaturePickerSheet(context);
    if (picked == null || !mounted) {
      return;
    }

    final currentPageNumber = _viewerController.pageNumber ?? 1;
    final pageIndex = (currentPageNumber - 1).clamp(0, 9999);
    ref.read(pdfEditorControllerProvider.notifier).addElement(
          EditorElement(
            id: IdGenerator.next(),
            pageIndex: pageIndex,
            x: 72,
            y: 220,
            width: 180,
            height: 72,
            type: picked.isImported
                ? EditorElementType.importedSignature
                : EditorElementType.drawnSignature,
            imagePath: picked.signature.imagePath,
          ),
          keepToolActive: false,
        );
  }

  Future<void> _openSignaturePickerForPage(
    int pageIndex,
    Offset point,
    PdfPage page,
  ) async {
    final picked = await showSignaturePickerSheet(context);
    if (picked == null || !mounted) {
      return;
    }
    ref.read(pdfEditorControllerProvider.notifier).addElement(
          EditorElement(
            id: IdGenerator.next(),
            pageIndex: pageIndex,
            x: point.dx - 90,
            y: point.dy - 36,
            width: 180,
            height: 72,
            type: picked.isImported
                ? EditorElementType.importedSignature
                : EditorElementType.drawnSignature,
            imagePath: picked.signature.imagePath,
          ).clampToPage(pageWidth: page.width, pageHeight: page.height),
          keepToolActive: false,
        );
  }

  Future<void> _editElement(EditorElement element) async {
    if (element.type == EditorElementType.text) {
      final text = await showTextElementDialog(
        context,
        title: 'Edit text',
        initialText: element.text ?? '',
      );
      if (text != null && mounted) {
        ref.read(pdfEditorControllerProvider.notifier).updateElement(
              element.copyWith(text: text),
            );
      }
    } else if (element.type == EditorElementType.date) {
      final dateText = await showDateElementDialog(
        context,
        initialDateText: element.text,
      );
      if (dateText != null && mounted) {
        ref.read(pdfEditorControllerProvider.notifier).updateElement(
              element.copyWith(text: dateText),
            );
      }
    }
  }

  Future<void> _saveEditedPdf() async {
    final editorState = ref.read(pdfEditorControllerProvider);
    if (editorState.isSaving || editorState.elements.isEmpty) {
      return;
    }

    final controller = ref.read(pdfEditorControllerProvider.notifier);
    controller.setSaving(true);
    try {
      final updated = await ref.read(pdfExportServiceProvider).exportEditedPdf(
            document: widget.document,
            elements: editorState.elements,
          );
      _autosaveTimer?.cancel();
      _lastSavedDraftJson = updated.annotationsJson;
      ref.invalidate(storageUsageBytesProvider);
      ref.invalidate(viewerDocumentProvider(widget.document.id));
      controller.markSaved();
      if (mounted) {
        setState(() {
          _isAutosaving = false;
          _showDraftSavedBadge = true;
        });
      }

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Edited PDF saved safely (original unchanged).'),
          action: SnackBarAction(
            label: 'View',
            onPressed: () => context.pushReplacement(
              '${AppRoutes.pdfViewer}?id=${updated.id}',
            ),
          ),
        ),
      );
    } on AppException catch (error) {
      controller.setSaving(false);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        'Unexpected error saving edited PDF',
        error: error,
        stackTrace: stackTrace,
        name: 'GED.Editor',
      );
      controller.setSaving(false);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save the edited PDF. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<PdfEditorState>(pdfEditorControllerProvider, (previous, next) {
      if (!next.isHydrated || previous == null || !previous.isHydrated) {
        return;
      }
      if (!identical(previous.elements, next.elements)) {
        _pendingDraftJson = EditorElement.encodeList(next.elements);
        _scheduleAutosave();
      }
    });

    final editorState = ref.watch(pdfEditorControllerProvider);
    final editorController = ref.read(pdfEditorControllerProvider.notifier);
    final selectedElement = editorState.selectedElement;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) {
          return;
        }
        await _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: _handleBack,
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.document.title,
                style: theme.textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (_isAutosaving || _showDraftSavedBadge)
                Text(
                  _isAutosaving ? 'Saving draft...' : 'Draft saved',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.primary,
                  ),
                ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: editorState.canUndo ? editorController.undo : null,
              tooltip: 'Undo',
              icon: const Icon(Icons.undo_rounded),
            ),
            IconButton(
              onPressed: editorState.canRedo ? editorController.redo : null,
              tooltip: 'Redo',
              icon: const Icon(Icons.redo_rounded),
            ),
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: FilledButton(
                onPressed: editorState.isSaving || editorState.elements.isEmpty
                    ? null
                    : _saveEditedPdf,
                child: editorState.isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Save'),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            if (editorState.activeTool == null &&
                editorState.elements.isEmpty &&
                editorState.isHydrated)
              Container(
                width: double.infinity,
                color: colorScheme.surfaceContainerHighest,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: Text(
                  'Choose Text, Signature, Date, or Checkmark below to start editing.',
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ),
            if (editorState.activeTool != null)
              Container(
                width: double.infinity,
                color: colorScheme.primaryContainer,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.touch_app_outlined,
                      size: 18,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        '${editorState.activeTool!.label} mode active — tap a page to place.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => editorController.selectTool(null),
                      child: const Text('Done'),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: ColoredBox(
                color: colorScheme.surfaceContainerHighest,
                child: PdfViewer.file(
                  widget.document.originalFilePath,
                  controller: _viewerController,
                  useProgressiveLoading: true,
                  params: PdfViewerParams(
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    panEnabled: !_isInteractingWithElement,
                    scaleEnabled: !_isInteractingWithElement,
                    pageOverlaysBuilder: (context, pageRect, page) {
                      final pageIndex = page.pageNumber - 1;
                      final pageElements =
                          editorState.elementsForPage(pageIndex);

                      return [
                        // Tap-to-place layer sits underneath existing elements.
                        Positioned.fill(
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onTapUp: (details) => _onTapPlaceElement(
                              localPosition: details.localPosition,
                              pageRectSize: pageRect.size,
                              page: page,
                            ),
                          ),
                        ),
                        if (_guidesPageIndex == pageIndex)
                          AlignmentGuidesOverlay(
                            guides: _activeGuides,
                            pageRectSize: pageRect.size,
                            pageWidthPt: page.width,
                            pageHeightPt: page.height,
                            color: colorScheme.primary,
                          ),
                        for (final element in pageElements)
                          EditorElementOverlay(
                            key: ValueKey(element.id),
                            element: element,
                            selected:
                                editorState.selectedElementId == element.id,
                            siblingElements: pageElements,
                            pageRectSize: pageRect.size,
                            pageWidthPt: page.width,
                            pageHeightPt: page.height,
                            onSelect: () =>
                                editorController.selectElement(element.id),
                            onDoubleTap: () => _editElement(element),
                            onDragStart: editorController.beginGesture,
                            onInteractionChanged: (active) {
                              if (_isInteractingWithElement != active) {
                                setState(
                                  () => _isInteractingWithElement = active,
                                );
                              }
                            },
                            onAlignmentGuidesChanged: (guides) {
                              setState(() {
                                _guidesPageIndex =
                                    guides.isEmpty ? -1 : pageIndex;
                                _activeGuides = guides;
                              });
                            },
                            onUpdate: (updated) =>
                                editorController.updateElement(
                              updated,
                              recordHistory: false,
                            ),
                          ),
                      ];
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selectedElement != null)
              EditorSelectionBar(
                element: selectedElement,
                onEdit: () => _editElement(selectedElement),
                onDuplicate: () => editorController.duplicateElement(
                  selectedElement.id,
                  pageWidth: _lastPageWidthPt,
                  pageHeight: _lastPageHeightPt,
                ),
                onNudge: (dx, dy) => editorController.nudgeSelected(
                  dx: dx,
                  dy: dy,
                  pageWidth: _lastPageWidthPt,
                  pageHeight: _lastPageHeightPt,
                ),
                onDelete: editorController.deleteSelected,
                onFontSizeChanged: (size) =>
                    editorController.updateSelectedStyle(fontSize: size),
                onColorChanged: (color) =>
                    editorController.updateSelectedStyle(colorValue: color),
              ),
            EditorBottomToolbar(
              activeTool: editorState.activeTool,
              onSelectText: () =>
                  editorController.selectTool(EditorElementType.text),
              onSelectSignature: _openSignaturePickerForCurrentPage,
              onSelectDate: () =>
                  editorController.selectTool(EditorElementType.date),
              onSelectCheckmark: () =>
                  editorController.selectTool(EditorElementType.checkmark),
            ),
          ],
        ),
      ),
    );
  }
}
