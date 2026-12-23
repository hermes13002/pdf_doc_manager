import 'package:flutter/material.dart';

import '../../core/theme/app_radius.dart';

/// Groups a list of related rows inside one rounded surface container with
/// crisp, slightly inset dividers separating each item.
class GroupedListContainer extends StatelessWidget {
  const GroupedListContainer({
    required this.itemCount,
    required this.itemBuilder,
    this.dividerIndent = 16.0,
    super.key,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.lgBorder,
        border: Border.all(color: colorScheme.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < itemCount; i++) ...[
            itemBuilder(context, i),
            if (i < itemCount - 1)
              Divider(
                height: 1,
                thickness: 1,
                indent: dividerIndent,
                color: colorScheme.outline.withValues(alpha: 0.75),
              ),
          ],
        ],
      ),
    );
  }
}

