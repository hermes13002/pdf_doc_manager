import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/extensions/date_time_extensions.dart';
import '../../domain/models/share_record.dart';

/// Displays a single sharing history record with clear distinction between
/// `Prepared`, `User confirmed`, and `Cancelled` states.
class ShareHistoryListItem extends StatelessWidget {
  const ShareHistoryListItem({
    required this.record,
    required this.onOpenDocument,
    this.onConfirmNow,
    super.key,
  });

  final ShareRecord record;
  final VoidCallback onOpenDocument;
  final VoidCallback? onConfirmNow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final (statusFg, statusBg, statusIcon) = _statusStyle(colorScheme);
    final docTitle = record.documentTitleSnapshot.trim().isEmpty
        ? 'PDF Document'
        : record.documentTitleSnapshot;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      docTitle,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${record.recipientSnapshot} • ${record.channel.label} • ${record.documentVersion.label}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs + 2,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: AppRadius.pillBorder,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 14, color: statusFg),
                    const SizedBox(width: 4),
                    Text(
                      record.status.label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: statusFg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  record.sharedAt.toFriendlyDate(),
                  style: theme.textTheme.bodySmall,
                ),
              ),
              if (record.status == ShareStatus.prepared && onConfirmNow != null)
                TextButton(
                  onPressed: onConfirmNow,
                  child: const Text('Confirm sent'),
                ),
              TextButton.icon(
                onPressed: onOpenDocument,
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('Open PDF'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  (Color, Color, IconData) _statusStyle(ColorScheme colorScheme) {
    return switch (record.status) {
      ShareStatus.userConfirmed => (
          AppColors.success,
          AppColors.successSurface,
          Icons.check_circle_outline_rounded,
        ),
      ShareStatus.prepared => (
          AppColors.warning,
          AppColors.warningSurface,
          Icons.schedule_rounded,
        ),
      ShareStatus.cancelled => (
          colorScheme.onSurfaceVariant,
          colorScheme.surfaceContainerHighest,
          Icons.cancel_outlined,
        ),
    };
  }
}

