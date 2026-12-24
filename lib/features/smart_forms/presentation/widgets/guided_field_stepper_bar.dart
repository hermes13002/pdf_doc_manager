import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../pdf_editor/domain/models/editor_element.dart';
import '../../../personal_profile/domain/services/autofill_matcher.dart';
import '../../domain/models/detected_form_field.dart';

/// Compact guided input bar docked above the keyboard so the highlighted PDF
/// field stays visible while the user enters information.
class GuidedFieldStepperBar extends StatefulWidget {
  const GuidedFieldStepperBar({
    required this.session,
    required this.elements,
    required this.activeField,
    required this.suggestion,
    required this.onApplyText,
    required this.onApplyDate,
    required this.onToggleCheckbox,
    required this.onSelectRadioOption,
    required this.onPickSignature,
    required this.onPrevious,
    required this.onSkip,
    required this.onNext,
    required this.onOpenChecklist,
    required this.onExitGuided,
    this.onAdjustBounds,
    this.onRenameField,
    this.onRemoveField,
    super.key,
  });

  final FormSessionState session;
  final List<EditorElement> elements;
  final DetectedFormField activeField;
  final AutofillSuggestion? suggestion;
  final ValueChanged<String> onApplyText;
  final ValueChanged<String> onApplyDate;
  final ValueChanged<bool> onToggleCheckbox;
  final ValueChanged<DetectedFormField> onSelectRadioOption;
  final VoidCallback onPickSignature;
  final VoidCallback onPrevious;
  final VoidCallback onSkip;
  final VoidCallback onNext;
  final VoidCallback onOpenChecklist;
  final VoidCallback onExitGuided;
  final void Function({double dx, double dy, double dWidth, double dHeight})?
      onAdjustBounds;
  final VoidCallback? onRenameField;
  final VoidCallback? onRemoveField;

  @override
  State<GuidedFieldStepperBar> createState() => _GuidedFieldStepperBarState();
}

class _GuidedFieldStepperBarState extends State<GuidedFieldStepperBar> {
  static final DateFormat _readableDate = DateFormat('MMM d, y');
  late final TextEditingController _textCtrl;
  String? _lastSyncedFieldId;
  bool _isAdjusting = false;

  @override
  void initState() {
    super.initState();
    _textCtrl = TextEditingController();
    _syncController();
  }

  @override
  void didUpdateWidget(covariant GuidedFieldStepperBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeField.id != widget.activeField.id) {
      _syncController();
    }
  }

  void _syncController() {
    _lastSyncedFieldId = widget.activeField.id;
    final linked = widget.activeField.findLinkedElement(widget.elements);
    final currentText = linked?.text ?? '';
    _textCtrl.value = TextEditingValue(
      text: currentText,
      selection: TextSelection.collapsed(offset: currentText.length),
    );
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  void _commitTextAndAdvance() {
    widget.onApplyText(_textCtrl.text.trim());
    widget.onNext();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      final formatted = _readableDate.format(picked);
      _textCtrl.text = formatted;
      widget.onApplyDate(formatted);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_lastSyncedFieldId != widget.activeField.id) {
      _syncController();
    }
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final field = widget.activeField;
    final index = widget.session.activeFieldIndex;
    final total = widget.session.fields.length;
    final completed = widget.session.completedCount(widget.elements);
    final linked = field.findLinkedElement(widget.elements);
    final status = field.resolveStatus(widget.elements);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          top: BorderSide(color: colorScheme.outline, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header row: progress, field label, checklist, exit.
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${index + 1} / $total',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      field.label,
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (widget.onAdjustBounds != null)
                    IconButton(
                      tooltip: _isAdjusting ? 'Done adjusting' : 'Adjust box',
                      visualDensity: VisualDensity.compact,
                      isSelected: _isAdjusting,
                      onPressed: () =>
                          setState(() => _isAdjusting = !_isAdjusting),
                      icon: Icon(
                        Icons.tune_rounded,
                        size: 20,
                        color: _isAdjusting ? colorScheme.primary : null,
                      ),
                    ),
                  TextButton.icon(
                    onPressed: widget.onOpenChecklist,
                    icon: const Icon(Icons.checklist_rounded, size: 18),
                    label: Text('$completed/$total'),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Switch to manual edit',
                    visualDensity: VisualDensity.compact,
                    onPressed: widget.onExitGuided,
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),

              if (_isAdjusting && widget.onAdjustBounds != null) ...[
                const SizedBox(height: 4),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      IconButton.outlined(
                        tooltip: 'Move left',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => widget.onAdjustBounds!(dx: -6),
                        icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      ),
                      IconButton.outlined(
                        tooltip: 'Move up',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => widget.onAdjustBounds!(dy: -6),
                        icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                      ),
                      IconButton.outlined(
                        tooltip: 'Move down',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => widget.onAdjustBounds!(dy: 6),
                        icon: const Icon(Icons.arrow_downward_rounded, size: 18),
                      ),
                      IconButton.outlined(
                        tooltip: 'Move right',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => widget.onAdjustBounds!(dx: 6),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      IconButton.outlined(
                        tooltip: 'Narrower',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => widget.onAdjustBounds!(dWidth: -16),
                        icon: const Icon(Icons.unfold_less_rounded, size: 18),
                      ),
                      IconButton.outlined(
                        tooltip: 'Wider',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => widget.onAdjustBounds!(dWidth: 16),
                        icon: const Icon(Icons.unfold_more_rounded, size: 18),
                      ),
                      if (widget.onRenameField != null)
                        IconButton.outlined(
                          tooltip: 'Rename field',
                          visualDensity: VisualDensity.compact,
                          onPressed: widget.onRenameField,
                          icon: const Icon(Icons.edit_outlined, size: 18),
                        ),
                      if (widget.onRemoveField != null)
                        IconButton.outlined(
                          tooltip: 'Remove field from list',
                          visualDensity: VisualDensity.compact,
                          onPressed: widget.onRemoveField,
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: colorScheme.error,
                          ),
                        ),
                    ],
                  ),
                ),
              ],

              // Autofill suggestion chip (always user-controlled).
              if (!_isAdjusting &&
                  widget.suggestion != null &&
                  (field.type == FormFieldType.text ||
                      field.type == FormFieldType.date)) ...[
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ActionChip(
                    avatar: Icon(
                      Icons.person_outline_rounded,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    label: Text(
                      'Use "${widget.suggestion!.value}"',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onPressed: () {
                      final value = widget.suggestion!.value;
                      _textCtrl.text = value;
                      if (field.type == FormFieldType.date) {
                        widget.onApplyDate(value);
                      } else {
                        widget.onApplyText(value);
                      }
                    },
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.xs),

              // Field-type-specific input control.
              _buildInputControl(context, field, linked, status),

              // Navigation row: Prev · Skip · Next.
              Row(
                children: [
                  TextButton.icon(
                    onPressed: widget.onPrevious,
                    icon: const Icon(Icons.chevron_left_rounded, size: 18),
                    label: const Text('Prev'),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: widget.onSkip,
                    child: const Text('Skip'),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  FilledButton.icon(
                    onPressed: () {
                      if (field.type == FormFieldType.text &&
                          _textCtrl.text.trim().isNotEmpty) {
                        _commitTextAndAdvance();
                      } else {
                        widget.onNext();
                      }
                    },
                    icon: const Icon(Icons.chevron_right_rounded, size: 18),
                    label: const Text('Next'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputControl(
    BuildContext context,
    DetectedFormField field,
    EditorElement? linked,
    FormFieldStatus status,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    switch (field.type) {
      case FormFieldType.text:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (field.choices.isNotEmpty) ...[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final choice in field.choices)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: ChoiceChip(
                          label: Text(choice),
                          selected: _textCtrl.text.trim() == choice,
                          onSelected: (_) {
                            _textCtrl.text = choice;
                            widget.onApplyText(choice);
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textCtrl,
                    minLines: 1,
                    maxLines: field.isMultiline ? 3 : 1,
                    textInputAction: field.isMultiline
                        ? TextInputAction.newline
                        : TextInputAction.done,
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: field.initialValue ?? 'Enter ${field.label}',
                    ),
                    onSubmitted: field.isMultiline
                        ? null
                        : (_) => _commitTextAndAdvance(),
                    onChanged: (val) {
                      if (val.trim().isNotEmpty) {
                        widget.onApplyText(val);
                      }
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                IconButton.filledTonal(
                  tooltip: 'Apply value',
                  onPressed: () => widget.onApplyText(_textCtrl.text.trim()),
                  icon: const Icon(Icons.check_rounded),
                ),
              ],
            ),
          ],
        );

      case FormFieldType.date:
        return Row(
          children: [
            Expanded(
              child: TextField(
                controller: _textCtrl,
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Pick or type date',
                  suffixIcon: IconButton(
                    tooltip: 'Choose from calendar',
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_month_outlined),
                  ),
                ),
                onChanged: (val) {
                  if (val.trim().isNotEmpty) {
                    widget.onApplyDate(val);
                  }
                },
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            OutlinedButton(
              onPressed: () {
                final today = _readableDate.format(DateTime.now());
                _textCtrl.text = today;
                widget.onApplyDate(today);
              },
              child: const Text('Today'),
            ),
          ],
        );

      case FormFieldType.checkbox:
        final isChecked = status == FormFieldStatus.completed;
        return SwitchListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(isChecked ? 'Checked' : 'Unchecked'),
          subtitle: Text(
            'Tap to toggle this checkbox on page ${field.pageIndex + 1}',
          ),
          value: isChecked,
          onChanged: widget.onToggleCheckbox,
        );

      case FormFieldType.radio:
        final siblings = widget.session.siblingsInRadioGroup(field);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final option in siblings)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: ChoiceChip(
                    avatar: Icon(
                      option.resolveStatus(widget.elements) ==
                              FormFieldStatus.completed
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    label: Text(option.optionLabel ?? option.label),
                    selected: option.resolveStatus(widget.elements) ==
                        FormFieldStatus.completed,
                    onSelected: (_) => widget.onSelectRadioOption(option),
                  ),
                ),
            ],
          ),
        );

      case FormFieldType.signature:
        final hasSignature = linked != null && linked.type.isSignature;
        return Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: widget.onPickSignature,
                icon: Icon(
                  hasSignature ? Icons.edit_outlined : Icons.draw_rounded,
                  size: 18,
                ),
                label: Text(
                  hasSignature
                      ? 'Replace signature'
                      : 'Choose or draw signature',
                ),
              ),
            ),
          ],
        );
    }
  }
}
