import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/extensions/date_time_extensions.dart';
import '../../domain/models/document_item.dart';

/// Accessible list row representing a single PDF document entry.
/// Designed to sit inside a `GroupedListContainer`.
class DocumentListItem extends StatelessWidget {
  const DocumentListItem({
    required this.document,
    required this.onTap,
    this.onShare,
    this.onDownload,
    this.onDelete,
    super.key,
  });

  final DocumentItem document;
  final VoidCallback onTap;
  final VoidCallback? onShare;
  final VoidCallback? onDownload;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 2,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 52,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: AppRadius.smBorder,
              ),
              child: Icon(
                Icons.picture_as_pdf_rounded,
                color: colorScheme.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    document.title,
                    style: theme.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _buildMetaLine(),
                    style: theme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: AppRadius.pillBorder,
              ),
              child: Text(
                document.status.label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (onShare != null)
              IconButton(
                tooltip: 'Share PDF',
                onPressed: onShare,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.share_outlined,
                  size: 20,
                  color: colorScheme.primary,
                ),
              ),
            if (onDownload != null || onDelete != null)
              PopupMenuButton<String>(
                tooltip: 'More options',
                onSelected: (value) {
                  if (value == 'download') {
                    onDownload?.call();
                  } else if (value == 'delete') {
                    onDelete?.call();
                  }
                },
                itemBuilder: (context) => [
                  if (onDownload != null)
                    PopupMenuItem(
                      value: 'download',
                      child: Row(
                        children: [
                          Icon(
                            Icons.download_outlined,
                            size: 18,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          const Text('Download PDF'),
                        ],
                      ),
                    ),
                  if (onDelete != null)
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: colorScheme.error,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            'Delete document',
                            style: TextStyle(color: colorScheme.error),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  String _buildMetaLine() {
    final parts = <String>[
      document.updatedAt.toFriendlyDate(),
      if (document.fileSizeBytes > 0) document.fileSizeBytes.toReadableFileSize(),
      if (document.pageCount > 0)
        '${document.pageCount} ${document.pageCount == 1 ? 'page' : 'pages'}',
    ];
    return parts.join(' • ');
  }
}
