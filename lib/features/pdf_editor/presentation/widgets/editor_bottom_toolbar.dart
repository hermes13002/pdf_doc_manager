import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/models/editor_element.dart';

/// Accessible bottom toolbar for choosing PDF editing tools.
class EditorBottomToolbar extends StatelessWidget {
  const EditorBottomToolbar({
    required this.activeTool,
    required this.onSelectText,
    required this.onSelectSignature,
    required this.onSelectDate,
    required this.onSelectCheckmark,
    this.onSelectMyInfo,
    super.key,
  });

  final EditorElementType? activeTool;
  final VoidCallback onSelectText;
  final VoidCallback onSelectSignature;
  final VoidCallback onSelectDate;
  final VoidCallback onSelectCheckmark;
  final VoidCallback? onSelectMyInfo;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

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
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: [
              _ToolButton(
                icon: Icons.text_fields_rounded,
                label: 'Text',
                selected: activeTool == EditorElementType.text,
                onTap: onSelectText,
              ),
              _ToolButton(
                icon: Icons.draw_outlined,
                label: 'Signature',
                selected: activeTool?.isSignature ?? false,
                onTap: onSelectSignature,
              ),
              _ToolButton(
                icon: Icons.calendar_today_outlined,
                label: 'Date',
                selected: activeTool == EditorElementType.date,
                onTap: onSelectDate,
              ),
              _ToolButton(
                icon: Icons.check_box_outlined,
                label: 'Check',
                selected: activeTool == EditorElementType.checkmark,
                onTap: onSelectCheckmark,
              ),
              if (onSelectMyInfo != null)
                _ToolButton(
                  icon: Icons.badge_outlined,
                  label: 'My Info',
                  selected: false,
                  onTap: onSelectMyInfo!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final fg = selected ? colorScheme.primary : colorScheme.onSurfaceVariant;
    final bg = selected ? colorScheme.primaryContainer : Colors.transparent;

    return Expanded(
      child: Material(
        color: bg,
        borderRadius: AppRadius.mdBorder,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.xs,
              horizontal: 4,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22, color: fg),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: fg,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

