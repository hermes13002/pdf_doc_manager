import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../pdf_editor/domain/models/editor_element.dart';
import '../../domain/models/detected_form_field.dart';

enum _ChecklistFilter { all, remaining, completed, skipped }

/// Organized checklist bottom sheet showing all detected form fields, overall
/// progress, filter chips, manual field addition, and a "Fill from My Info" action.
Future<void> showFormChecklistSheet(
  BuildContext context, {
  required FormSessionState session,
  required List<EditorElement> elements,
  required int autofillMatchCount,
  required ValueChanged<DetectedFormField> onSelectField,
  required VoidCallback onReviewAutofill,
  required VoidCallback onRescan,
  VoidCallback? onAddField,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _FormChecklistSheet(
      session: session,
      elements: elements,
      autofillMatchCount: autofillMatchCount,
      onSelectField: onSelectField,
      onReviewAutofill: onReviewAutofill,
      onRescan: onRescan,
      onAddField: onAddField,
    ),
  );
}

class _FormChecklistSheet extends StatefulWidget {
  const _FormChecklistSheet({
    required this.session,
    required this.elements,
    required this.autofillMatchCount,
    required this.onSelectField,
    required this.onReviewAutofill,
    required this.onRescan,
    this.onAddField,
  });

  final FormSessionState session;
  final List<EditorElement> elements;
  final int autofillMatchCount;
  final ValueChanged<DetectedFormField> onSelectField;
  final VoidCallback onReviewAutofill;
  final VoidCallback onRescan;
  final VoidCallback? onAddField;

  @override
  State<_FormChecklistSheet> createState() => _FormChecklistSheetState();
}

class _FormChecklistSheetState extends State<_FormChecklistSheet> {
  _ChecklistFilter _filter = _ChecklistFilter.all;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final fields = widget.session.fields;
    final completed = widget.session.completedCount(widget.elements);
    final skipped = widget.session.skippedCount(widget.elements);
    final pending = widget.session.pendingCount(widget.elements);
    final progress = widget.session.progress(widget.elements);

    final filtered = fields.where((field) {
      final status = field.resolveStatus(widget.elements);
      return switch (_filter) {
        _ChecklistFilter.all => true,
        _ChecklistFilter.remaining => status == FormFieldStatus.pending,
        _ChecklistFilter.completed => status == FormFieldStatus.completed,
        _ChecklistFilter.skipped => status == FormFieldStatus.skipped,
      };
    }).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.68,
      minChildSize: 0.42,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.sm,
            AppSpacing.screenPadding,
            AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: colorScheme.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Form checklist', style: theme.textTheme.titleLarge),
                        Text(
                          '$completed of ${fields.length} completed'
                          '${skipped > 0 ? ' · $skipped skipped' : ''}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (widget.onAddField != null)
                    IconButton(
                      tooltip: 'Add missed field',
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onAddField!();
                      },
                      icon: const Icon(Icons.add_box_outlined),
                    ),
                  IconButton(
                    tooltip: 'Re-scan document',
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onRescan();
                    },
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                ),
              ),
              if (widget.autofillMatchCount > 0) ...[
                const SizedBox(height: AppSpacing.md),
                FilledButton.tonalIcon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onReviewAutofill();
                  },
                  icon: const Icon(Icons.person_outline_rounded, size: 18),
                  label: Text(
                    'Fill ${widget.autofillMatchCount} matching '
                    '${widget.autofillMatchCount == 1 ? 'field' : 'fields'} from My Info',
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'All (${fields.length})',
                      selected: _filter == _ChecklistFilter.all,
                      onSelected: () =>
                          setState(() => _filter = _ChecklistFilter.all),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    _FilterChip(
                      label: 'Remaining ($pending)',
                      selected: _filter == _ChecklistFilter.remaining,
                      onSelected: () =>
                          setState(() => _filter = _ChecklistFilter.remaining),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    _FilterChip(
                      label: 'Completed ($completed)',
                      selected: _filter == _ChecklistFilter.completed,
                      onSelected: () =>
                          setState(() => _filter = _ChecklistFilter.completed),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    _FilterChip(
                      label: 'Skipped ($skipped)',
                      selected: _filter == _ChecklistFilter.skipped,
                      onSelected: () =>
                          setState(() => _filter = _ChecklistFilter.skipped),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'No fields in this filter.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      )
                    : ListView.separated(
                        controller: scrollController,
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.xs),
                        itemBuilder: (context, index) {
                          final field = filtered[index];
                          final status = field.resolveStatus(widget.elements);
                          final isActive =
                              field.id == widget.session.activeFieldId;
                          final linked =
                              field.findLinkedElement(widget.elements);
                          return _ChecklistFieldTile(
                            field: field,
                            status: status,
                            isActive: isActive,
                            previewText: _previewFor(field, linked),
                            onTap: () {
                              Navigator.of(context).pop();
                              widget.onSelectField(field);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _previewFor(DetectedFormField field, EditorElement? linked) {
    if (linked != null) {
      return switch (linked.type) {
        EditorElementType.text ||
        EditorElementType.date =>
          (linked.text ?? '').trim(),
        EditorElementType.checkmark => 'Checked',
        EditorElementType.radioMark => 'Selected',
        EditorElementType.drawnSignature ||
        EditorElementType.importedSignature =>
          'Signature placed',
      };
    }
    return field.type.label;
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}

class _ChecklistFieldTile extends StatelessWidget {
  const _ChecklistFieldTile({
    required this.field,
    required this.status,
    required this.isActive,
    required this.previewText,
    required this.onTap,
  });

  final DetectedFormField field;
  final FormFieldStatus status;
  final bool isActive;
  final String previewText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final (IconData statusIcon, Color statusColor) = switch (status) {
      FormFieldStatus.completed => (
          Icons.check_circle_rounded,
          AppColors.success,
        ),
      FormFieldStatus.skipped => (
          Icons.skip_next_rounded,
          AppColors.warning,
        ),
      FormFieldStatus.pending => (
          Icons.radio_button_unchecked_rounded,
          colorScheme.onSurfaceVariant,
        ),
    };

    return Material(
      color: isActive ? colorScheme.primaryContainer : colorScheme.surface,
      borderRadius: AppRadius.mdBorder,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdBorder,
            border: Border.all(
              color: isActive ? colorScheme.primary : colorScheme.outline,
              width: isActive ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(statusIcon, color: statusColor, size: 22),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      field.type == FormFieldType.radio &&
                              field.optionLabel != null
                          ? '${field.label} — ${field.optionLabel}'
                          : field.label,
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$previewText · Page ${field.pageIndex + 1}'
                      '${status == FormFieldStatus.skipped ? ' · Skipped' : ''}',
                      style: theme.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                _typeIcon(field.type),
                size: 18,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _typeIcon(FormFieldType type) {
    return switch (type) {
      FormFieldType.text => Icons.text_fields_rounded,
      FormFieldType.date => Icons.calendar_today_outlined,
      FormFieldType.checkbox => Icons.check_box_outlined,
      FormFieldType.radio => Icons.radio_button_checked_rounded,
      FormFieldType.signature => Icons.draw_outlined,
    };
  }
}
