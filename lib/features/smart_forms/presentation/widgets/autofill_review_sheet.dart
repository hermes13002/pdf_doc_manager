import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/smart_form_providers.dart';

/// Opens a preview sheet where users explicitly review and approve/uncheck
/// matched profile values before anything is applied to the form.
Future<List<AutofillReviewItem>?> showAutofillReviewSheet(
  BuildContext context, {
  required List<AutofillReviewItem> suggestions,
}) {
  return showModalBottomSheet<List<AutofillReviewItem>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _AutofillReviewSheet(initialItems: suggestions),
  );
}

class _AutofillReviewSheet extends StatefulWidget {
  const _AutofillReviewSheet({required this.initialItems});

  final List<AutofillReviewItem> initialItems;

  @override
  State<_AutofillReviewSheet> createState() => _AutofillReviewSheetState();
}

class _AutofillReviewSheetState extends State<_AutofillReviewSheet> {
  late List<AutofillReviewItem> _items;

  @override
  void initState() {
    super.initState();
    _items = List<AutofillReviewItem>.from(widget.initialItems);
  }

  int get _selectedCount => _items.where((item) => item.selected).length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.md,
        AppSpacing.screenPadding,
        AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.playlist_add_check_rounded, color: colorScheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Fill from My Info',
                  style: theme.textTheme.titleLarge,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Uncheck anything you do not want filled from your saved profile.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 360),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: _items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
              itemBuilder: (context, index) {
                final item = _items[index];
                return Material(
                  color: colorScheme.surface,
                  borderRadius: AppRadius.mdBorder,
                  clipBehavior: Clip.antiAlias,
                  child: CheckboxListTile(
                    value: item.selected,
                    onChanged: (checked) {
                      setState(() {
                        _items[index] =
                            item.copyWith(selected: checked ?? false);
                      });
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.mdBorder,
                      side: BorderSide(color: colorScheme.outline),
                    ),
                    title: Text(
                      item.field.label,
                      style: theme.textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      '${item.suggestion.value}  ·  Page ${item.field.pageIndex + 1}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: _selectedCount == 0
                ? null
                : () => Navigator.of(context).pop(_items),
            icon: const Icon(Icons.check_rounded),
            label: Text(
              _selectedCount == 0
                  ? 'Select fields to autofill'
                  : 'Apply $_selectedCount ${_selectedCount == 1 ? 'field' : 'fields'}',
            ),
          ),
        ],
      ),
    );
  }
}
