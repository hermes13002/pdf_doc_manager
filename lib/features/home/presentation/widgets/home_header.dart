import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';

/// Top greeting for the Home screen.
class HomeHeader extends StatelessWidget {
  const HomeHeader({this.firstName, super.key});

  final String? firstName;

  String _greeting() {
    final hour = DateTime.now().hour;
    final base = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    final name = firstName?.trim();
    if (name == null || name.isEmpty) {
      return base;
    }
    return '$base, $name';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(),
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'Ready to sign?',
                style: theme.textTheme.headlineMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

