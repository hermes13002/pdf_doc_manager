import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/models/detected_form_field.dart';

/// Result returned from [showAddManualFieldDialog].
class ManualFieldSpec {
  const ManualFieldSpec({required this.label, required this.type});

  final String label;
  final FormFieldType type;
}

/// Compact dialog allowing users to add a missed field directly to Guided Mode.
Future<ManualFieldSpec?> showAddManualFieldDialog(BuildContext context) {
  return showDialog<ManualFieldSpec>(
    context: context,
    builder: (context) => const _AddManualFieldDialog(),
  );
}

class _AddManualFieldDialog extends StatefulWidget {
  const _AddManualFieldDialog();

  @override
  State<_AddManualFieldDialog> createState() => _AddManualFieldDialogState();
}

class _AddManualFieldDialogState extends State<_AddManualFieldDialog> {
  final _labelCtrl = TextEditingController();
  FormFieldType _type = FormFieldType.text;

  @override
  void dispose() {
    _labelCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final label = _labelCtrl.text.trim();
    if (label.isEmpty) {
      return;
    }
    Navigator.of(context).pop(ManualFieldSpec(label: label, type: _type));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add field'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _labelCtrl,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Field label',
              hintText: 'e.g. Account Holder, Date Signed',
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final type in const [
                FormFieldType.text,
                FormFieldType.date,
                FormFieldType.checkbox,
                FormFieldType.signature,
              ])
                ChoiceChip(
                  label: Text(type.label),
                  selected: _type == type,
                  onSelected: (_) => setState(() => _type = type),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _labelCtrl.text.trim().isEmpty ? null : _submit,
          child: const Text('Add'),
        ),
      ],
    );
  }
}

/// Compact dialog to rename a detected field in the guided checklist.
Future<String?> showRenameFieldDialog(
  BuildContext context, {
  required String currentLabel,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _RenameFieldDialog(currentLabel: currentLabel),
  );
}

class _RenameFieldDialog extends StatefulWidget {
  const _RenameFieldDialog({required this.currentLabel});

  final String currentLabel;

  @override
  State<_RenameFieldDialog> createState() => _RenameFieldDialogState();
}

class _RenameFieldDialogState extends State<_RenameFieldDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.currentLabel);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) {
      return;
    }
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Rename field'),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Field label'),
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _ctrl.text.trim().isEmpty ? null : _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

/// Action chosen on [showFormCompletedSheet].
enum FormCompletedAction { save, reviewChecklist, keepEditing }

/// Plain, calm prompt shown once every field in the checklist is handled.
Future<FormCompletedAction?> showFormCompletedSheet(
  BuildContext context, {
  required int completedCount,
  required int totalCount,
  required int skippedCount,
}) {
  return showModalBottomSheet<FormCompletedAction>(
    context: context,
    useSafeArea: true,
    builder: (context) {
      final theme = Theme.of(context);
      final skippedNote = skippedCount > 0
          ? ' ($skippedCount skipped)'
          : '';
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.lg,
          AppSpacing.screenPadding,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.success,
                  size: 28,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        skippedCount > 0
                            ? 'Form ready to review'
                            : 'All fields completed',
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(
                        '$completedCount of $totalCount completed$skippedNote.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Save a finished copy while keeping the original PDF unchanged, or review the document first.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: () =>
                  Navigator.of(context).pop(FormCompletedAction.save),
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save PDF'),
            ),
            const SizedBox(height: AppSpacing.xs),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context)
                  .pop(FormCompletedAction.reviewChecklist),
              icon: const Icon(Icons.checklist_rounded),
              label: const Text('Review checklist'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(FormCompletedAction.keepEditing),
              child: const Text('Keep editing'),
            ),
          ],
        ),
      );
    },
  );
}
