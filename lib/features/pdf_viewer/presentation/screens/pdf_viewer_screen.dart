import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../shared/extensions/date_time_extensions.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../documents/domain/models/document_item.dart';
import '../../../documents/presentation/delete_document_flow.dart';
import '../../../documents/presentation/download_document_flow.dart';
import '../../../documents/presentation/open_pdf_flow.dart';
import '../../../documents/presentation/providers/document_providers.dart';
import '../../../sharing/presentation/widgets/share_document_sheet.dart';
import '../../../smart_forms/domain/models/detected_form_field.dart';
import '../../../smart_forms/presentation/providers/smart_form_providers.dart';
import '../providers/pdf_viewer_providers.dart';
import '../widgets/pdf_viewer_bottom_bar.dart';

/// Displays an imported PDF document with scrolling, zooming, and page navigation.
class PdfViewerScreen extends ConsumerWidget {
  const PdfViewerScreen({this.documentId, super.key});

  final String? documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = documentId;
    if (id == null || id.trim().isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Open PDF')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: Center(
              child: AppEmptyState(
                icon: Icons.upload_file_rounded,
                title: 'No document selected',
                description:
                    'Choose a PDF from your phone to open and read it in GED.',
                actionLabel: 'Open PDF',
                onAction: () => openPdfImportFlow(
                  context,
                  ref,
                  replaceCurrentRoute: true,
                ),
              ),
            ),
          ),
        ),
      );
    }

    final documentAsync = ref.watch(viewerDocumentProvider(id));

    return documentAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Loading PDF...')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(title: const Text('PDF Viewer')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: Center(
              child: AppEmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Could not open document',
                description:
                    'There was a problem reading this document record from your device.',
                actionLabel: 'Back',
                onAction: () => context.pop(),
              ),
            ),
          ),
        ),
      ),
      data: (document) {
        if (document == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('PDF Viewer')),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                child: Center(
                  child: AppEmptyState(
                    icon: Icons.find_in_page_outlined,
                    title: 'Document not found',
                    description:
                        'This document is no longer in your GED library.',
                    actionLabel: 'Open another PDF',
                    onAction: () => openPdfImportFlow(
                      context,
                      ref,
                      replaceCurrentRoute: true,
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        final activePath = document.editedFilePath ?? document.originalFilePath;
        final fileExistsAsync = ref.watch(viewerFileExistsProvider(activePath));

        return fileExistsAsync.when(
          loading: () => Scaffold(
            appBar: AppBar(title: Text(document.title)),
            body: const Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => _MissingFileScaffold(
            document: document,
            onImportAnother: () => openPdfImportFlow(
              context,
              ref,
              replaceCurrentRoute: true,
            ),
          ),
          data: (exists) {
            if (!exists) {
              return _MissingFileScaffold(
                document: document,
                onImportAnother: () => openPdfImportFlow(
                  context,
                  ref,
                  replaceCurrentRoute: true,
                ),
              );
            }

            return _ActivePdfViewer(document: document);
          },
        );
      },
    );
  }
}

class _MissingFileScaffold extends StatelessWidget {
  const _MissingFileScaffold({
    required this.document,
    required this.onImportAnother,
  });

  final DocumentItem document;
  final VoidCallback onImportAnother;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          document.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Center(
            child: AppEmptyState(
              icon: Icons.broken_image_outlined,
              title: 'PDF file is missing',
              description:
                  'The local copy of "${document.title}" could not be found on this device.',
              actionLabel: 'Import another PDF',
              onAction: onImportAnother,
            ),
          ),
        ),
      ),
    );
  }
}

enum _ViewerMenuAction {
  goToPage,
  resetZoom,
  toggleVersion,
  details,
  openAnother,
  deleteDocument,
}

class _ActivePdfViewer extends ConsumerStatefulWidget {
  const _ActivePdfViewer({required this.document});

  final DocumentItem document;

  @override
  ConsumerState<_ActivePdfViewer> createState() => _ActivePdfViewerState();
}

class _ActivePdfViewerState extends ConsumerState<_ActivePdfViewer> {
  final PdfViewerController _controller = PdfViewerController();

  int _currentPage = 1;
  int _totalPages = 0;
  bool _isReady = false;
  bool _showOriginal = false;

  String get _displayedPath {
    if (_showOriginal || widget.document.editedFilePath == null) {
      return widget.document.originalFilePath;
    }
    return widget.document.editedFilePath!;
  }

  @override
  void initState() {
    super.initState();
    _totalPages = widget.document.pageCount;
  }

  void _onViewerReady(PdfDocument doc, PdfViewerController controller) {
    if (!mounted) {
      return;
    }
    AppLogger.info(
      'PDF viewer ready: id=${widget.document.id}, pages=${doc.pages.length}, initialPage=${controller.pageNumber ?? 1}',
      name: 'GED.Viewer',
    );
    setState(() {
      _isReady = true;
      _totalPages = doc.pages.length;
      _currentPage = controller.pageNumber ?? 1;
    });

    // Persist discovered page count & last opened timestamp for Recently Edited.
    ref.read(documentRepositoryProvider).markOpened(
          widget.document.id,
          pageCount: doc.pages.length,
        );
  }

  void _onPageChanged(int? pageNumber) {
    if (!mounted || pageNumber == null || pageNumber == _currentPage) {
      return;
    }
    AppLogger.info(
      'PDF page changed: $_currentPage -> $pageNumber / $_totalPages',
      name: 'GED.Viewer',
    );
    setState(() {
      _currentPage = pageNumber;
    });
  }

  void _goToPage(int page) {
    if (!_isReady || _totalPages <= 0) {
      return;
    }
    final clamped = page.clamp(1, _totalPages);
    AppLogger.info(
      'Navigating to page $clamped of $_totalPages',
      name: 'GED.Viewer',
    );
    _controller.goToPage(pageNumber: clamped);
  }

  void _resetZoom() {
    if (!_isReady) {
      return;
    }
    AppLogger.info('Resetting zoom to fit page $_currentPage', name: 'GED.Viewer');
    _controller.goToPage(pageNumber: _currentPage);
  }

  Future<void> _showJumpToPageDialog() async {
    AppLogger.info(
      'Opening jump-to-page dialog (current=$_currentPage, total=$_totalPages)',
      name: 'GED.Viewer',
    );
    final result = await showDialog<int>(
      context: context,
      builder: (context) => _JumpToPageDialog(
        initialPage: _currentPage,
        totalPages: _totalPages,
      ),
    );

    if (result != null && mounted) {
      _goToPage(result);
    }
  }

  void _showDetailsDialog() {
    final doc = widget.document;
    final pagesLabel = _totalPages > 0 ? '$_totalPages' : 'Unknown';

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Document details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DetailRow(label: 'Name', value: doc.title),
            const SizedBox(height: AppSpacing.xs),
            _DetailRow(label: 'Pages', value: pagesLabel),
            const SizedBox(height: AppSpacing.xs),
            _DetailRow(
              label: 'File size',
              value: doc.fileSizeBytes.toReadableFileSize(),
            ),
            const SizedBox(height: AppSpacing.xs),
            _DetailRow(
              label: 'Status',
              value: doc.status.label,
            ),
            const SizedBox(height: AppSpacing.xs),
            _DetailRow(
              label: 'Added',
              value: doc.createdAt.toFriendlyDate(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleMenuAction(_ViewerMenuAction action) async {
    switch (action) {
      case _ViewerMenuAction.goToPage:
        _showJumpToPageDialog();
      case _ViewerMenuAction.resetZoom:
        _resetZoom();
      case _ViewerMenuAction.toggleVersion:
        setState(() {
          _showOriginal = !_showOriginal;
          _isReady = false;
        });
      case _ViewerMenuAction.details:
        _showDetailsDialog();
      case _ViewerMenuAction.openAnother:
        openPdfImportFlow(context, ref, replaceCurrentRoute: true);
      case _ViewerMenuAction.deleteDocument:
        final deleted =
            await confirmAndDeleteDocument(context, ref, widget.document);
        if (deleted && mounted) {
          context.pop();
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasEditedVersion = widget.document.editedFilePath != null;

    // Quietly auto-scan the original PDF in the background so users can jump
    // straight into guided filling whenever interactive form fields exist.
    final savedSession =
        FormSessionState.tryDecode(widget.document.formSessionJson);
    final detectedFieldsAsync = savedSession != null
        ? AsyncValue.data(savedSession.fields)
        : ref.watch(
            detectedFormPreviewProvider(widget.document.originalFilePath),
          );
    final detectedCount = detectedFieldsAsync.value?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.document.title,
          style: theme.textTheme.titleLarge,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Download PDF',
            onPressed: () => downloadDocumentFlow(
              context,
              widget.document,
              useOriginal: _showOriginal ? true : null,
            ),
            icon: const Icon(Icons.download_outlined),
          ),
          IconButton(
            tooltip: 'Share PDF',
            onPressed: () =>
                showShareDocumentFlow(context, ref, widget.document),
            icon: const Icon(Icons.share_outlined),
          ),
          IconButton(
            tooltip: 'Edit PDF',
            onPressed: () => context.push(
              '${AppRoutes.pdfEditor}?id=${widget.document.id}',
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<_ViewerMenuAction>(
            tooltip: 'More actions',
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              if (_isReady && _totalPages > 1)
                const PopupMenuItem(
                  value: _ViewerMenuAction.goToPage,
                  child: Text('Go to page...'),
                ),
              if (_isReady)
                const PopupMenuItem(
                  value: _ViewerMenuAction.resetZoom,
                  child: Text('Fit to screen'),
                ),
              if (hasEditedVersion)
                PopupMenuItem(
                  value: _ViewerMenuAction.toggleVersion,
                  child: Text(
                    _showOriginal ? 'View edited copy' : 'View original copy',
                  ),
                ),
              const PopupMenuItem(
                value: _ViewerMenuAction.details,
                child: Text('Document details'),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: _ViewerMenuAction.openAnother,
                child: Text('Open another PDF'),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: _ViewerMenuAction.deleteDocument,
                child: Text(
                  'Delete document',
                  style: TextStyle(color: colorScheme.error),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          ColoredBox(
            color: colorScheme.surfaceContainerHighest,
            child: PdfViewer.file(
              _displayedPath,
              key: ValueKey(_displayedPath),
              controller: _controller,
              useProgressiveLoading: true,
              params: PdfViewerParams(
                backgroundColor: colorScheme.surfaceContainerHighest,
                onViewerReady: _onViewerReady,
                onPageChanged: _onPageChanged,
                loadingBannerBuilder: (context, bytesDownloaded, totalBytes) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                },
                errorBannerBuilder:
                    (context, error, stackTrace, documentRef) {
                  AppLogger.error(
                    'PDF viewer render error for id=${widget.document.id}',
                    error: error,
                    stackTrace: stackTrace,
                    name: 'GED.Viewer',
                  );
                  return Padding(
                    padding: const EdgeInsets.all(AppSpacing.screenPadding),
                    child: Center(
                      child: AppEmptyState(
                        icon: Icons.error_outline_rounded,
                        title: 'Cannot display this PDF',
                        description:
                            'The file appears to be damaged or unreadable. Try opening another copy.',
                        actionLabel: 'Open another PDF',
                        onAction: () => openPdfImportFlow(
                          context,
                          ref,
                          replaceCurrentRoute: true,
                        ),
                      ),
                    ),
                  );
                },
                viewerOverlayBuilder: (context, size, handleLinkTap) => [
                  PdfViewerScrollThumb(
                    controller: _controller,
                    orientation: ScrollbarOrientation.right,
                    thumbSize: const Size(36, 48),
                    thumbBuilder:
                        (context, thumbSize, pageNumber, controller) {
                      return DecoratedBox(
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.9),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(10),
                            bottomLeft: Radius.circular(10),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            pageNumber?.toString() ?? '',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          if (detectedCount > 0)
            Positioned(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: AppSpacing.md,
              child: Center(
                child: Material(
                  elevation: 1.5,
                  color: colorScheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: colorScheme.primary, width: 1.2),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push(
                      '${AppRoutes.pdfEditor}?id=${widget.document.id}&guided=1',
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.assignment_outlined,
                            size: 18,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            savedSession != null
                                ? 'Continue form ($detectedCount ${detectedCount == 1 ? 'field' : 'fields'})'
                                : 'Fill form ($detectedCount ${detectedCount == 1 ? 'field' : 'fields'})',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: PdfViewerBottomBar(
        currentPage: _currentPage,
        totalPages: _totalPages,
        isReady: _isReady,
        onPreviousPage: () => _goToPage(_currentPage - 1),
        onNextPage: () => _goToPage(_currentPage + 1),
        onJumpToPage: _showJumpToPageDialog,
        onZoomOut: () => _controller.zoomDown(),
        onZoomIn: () => _controller.zoomUp(),
      ),
    );
  }
}

class _JumpToPageDialog extends StatefulWidget {
  const _JumpToPageDialog({
    required this.initialPage,
    required this.totalPages,
  });

  final int initialPage;
  final int totalPages;

  @override
  State<_JumpToPageDialog> createState() => _JumpToPageDialogState();
}

class _JumpToPageDialogState extends State<_JumpToPageDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.initialPage}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit([String? rawValue]) {
    final text = (rawValue ?? _controller.text).trim();
    final parsed = int.tryParse(text);
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Go to page'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: 'Page number (1–${widget.totalPages})',
        ),
        onSubmitted: _submit,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => _submit(),
          child: const Text('Go'),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 82,
          child: Text(label, style: theme.textTheme.bodySmall),
        ),
        Expanded(
          child: Text(value, style: theme.textTheme.bodyLarge),
        ),
      ],
    );
  }
}
