import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/models/editor_element.dart';

const List<(int argb, String label)> kEditorTextPalette = [
  (0xFF252A26, 'Charcoal'),
  (0xFF245C48, 'Forest green'),
  (0xFF1D4E89, 'Navy blue'),
  (0xFF8C2D2A, 'Deep red'),
];

/// Contextual action and styling bar shown above the bottom toolbar whenever
/// an element is selected in the PDF editor.
class EditorSelectionBar extends StatelessWidget {
  const EditorSelectionBar({
    required this.element,
    required this.onEdit,
    required this.onDuplicate,
    required this.onNudge,
    required this.onDelete,
    required this.onFontSizeChanged,
    required this.onColorChanged,
    super.key,
  });

  final EditorElement element;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
  final void Function(double dx, double dy) onNudge;
  final VoidCallback onDelete;
  final ValueChanged<double> onFontSizeChanged;
  final ValueChanged<int> onColorChanged;

  static const double _stepPt = 2.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final showTextStyle = element.type.isTextual;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        border: Border(
          top: BorderSide(color: colorScheme.outline, width: 1),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs + 2,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Row 1: Actions & directional nudge buttons
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  if (showTextStyle)
                    _CompactIconAction(
                      icon: Icons.edit_outlined,
                      tooltip: 'Edit text',
                      onTap: onEdit,
                    ),
                  _CompactIconAction(
                    icon: Icons.copy_rounded,
                    tooltip: 'Duplicate',
                    onTap: onDuplicate,
                  ),
                  const SizedBox(width: 4),
                  SizedBox(
                    height: 22,
                    child: VerticalDivider(color: colorScheme.outline, width: 1),
                  ),
                  const SizedBox(width: 4),
                  _CompactIconAction(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Move left',
                    onTap: () => onNudge(-_stepPt, 0),
                  ),
                  _CompactIconAction(
                    icon: Icons.arrow_upward_rounded,
                    tooltip: 'Move up',
                    onTap: () => onNudge(0, -_stepPt),
                  ),
                  _CompactIconAction(
                    icon: Icons.arrow_downward_rounded,
                    tooltip: 'Move down',
                    onTap: () => onNudge(0, _stepPt),
                  ),
                  _CompactIconAction(
                    icon: Icons.arrow_forward_rounded,
                    tooltip: 'Move right',
                    onTap: () => onNudge(_stepPt, 0),
                  ),
                  const SizedBox(width: 4),
                  SizedBox(
                    height: 22,
                    child: VerticalDivider(color: colorScheme.outline, width: 1),
                  ),
                  const SizedBox(width: 4),
                  _CompactIconAction(
                    icon: Icons.delete_outline_rounded,
                    tooltip: 'Delete',
                    color: colorScheme.error,
                    onTap: onDelete,
                  ),
                ],
              ),
            ),
            // Row 2: Live font size and color controls for active text/date boxes
            if (showTextStyle) ...[
              const SizedBox(height: 4),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Decrease font size',
                      onPressed: element.fontSize > 10
                          ? () => onFontSizeChanged(element.fontSize - 2)
                          : null,
                      icon: const Icon(Icons.text_decrease_rounded, size: 18),
                    ),
                    Text(
                      '${element.fontSize.round()} pt',
                      style: theme.textTheme.labelMedium,
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Increase font size',
                      onPressed: element.fontSize < 48
                          ? () => onFontSizeChanged(element.fontSize + 2)
                          : null,
                      icon: const Icon(Icons.text_increase_rounded, size: 18),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    for (final (argb, colorLabel) in kEditorTextPalette)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: Semantics(
                          button: true,
                          selected: element.colorValue == argb,
                          label: '$colorLabel text color',
                          child: InkWell(
                            onTap: () => onColorChanged(argb),
                            customBorder: const CircleBorder(),
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: Color(argb),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: element.colorValue == argb
                                        ? colorScheme.primary
                                        : Colors.white,
                                    width: element.colorValue == argb ? 2.5 : 1.5,
                                  ),
                                ),
                                child: element.colorValue == argb
                                    ? const Icon(
                                        Icons.check_rounded,
                                        size: 14,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CompactIconAction extends StatelessWidget {
  const _CompactIconAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      icon: Icon(icon, size: 20, color: color),
    );
  }
}

