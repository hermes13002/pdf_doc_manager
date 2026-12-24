import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';

/// Uncluttered bottom control bar for PDF page navigation and zoom.
class PdfViewerBottomBar extends StatelessWidget {
  const PdfViewerBottomBar({
    required this.currentPage,
    required this.totalPages,
    required this.isReady,
    required this.onPreviousPage,
    required this.onNextPage,
    required this.onJumpToPage,
    required this.onZoomOut,
    required this.onZoomIn,
    super.key,
  });

  final int currentPage;
  final int totalPages;
  final bool isReady;
  final VoidCallback onPreviousPage;
  final VoidCallback onNextPage;
  final VoidCallback onJumpToPage;
  final VoidCallback onZoomOut;
  final VoidCallback onZoomIn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final canGoPrevious = isReady && currentPage > 1;
    final canGoNext = isReady && totalPages > 0 && currentPage < totalPages;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          top: BorderSide(color: colorScheme.outline, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xxs + 2,
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: canGoPrevious ? onPreviousPage : null,
                tooltip: 'Previous page',
                icon: const Icon(Icons.chevron_left_rounded, size: 28),
              ),
              Expanded(
                child: Semantics(
                  button: isReady && totalPages > 1,
                  label: totalPages > 0
                      ? 'Page $currentPage of $totalPages. Tap to jump to a page.'
                      : 'Loading pages',
                  child: InkWell(
                    onTap: isReady && totalPages > 1 ? onJumpToPage : null,
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                        horizontal: AppSpacing.xs,
                      ),
                      child: Text(
                        totalPages > 0
                            ? 'Page $currentPage of $totalPages'
                            : 'Loading...',
                        style: theme.textTheme.labelMedium,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: canGoNext ? onNextPage : null,
                tooltip: 'Next page',
                icon: const Icon(Icons.chevron_right_rounded, size: 28),
              ),
              const SizedBox(width: AppSpacing.xxs),
              SizedBox(
                height: 24,
                child: VerticalDivider(color: colorScheme.outline, width: 1),
              ),
              const SizedBox(width: AppSpacing.xxs),
              IconButton(
                onPressed: isReady ? onZoomOut : null,
                tooltip: 'Zoom out',
                icon: const Icon(Icons.remove_rounded),
              ),
              IconButton(
                onPressed: isReady ? onZoomIn : null,
                tooltip: 'Zoom in',
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

