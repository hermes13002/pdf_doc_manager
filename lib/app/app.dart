import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/core_providers.dart';
import '../core/theme/app_theme.dart';
import '../features/personal_profile/presentation/providers/user_profile_providers.dart';
import '../features/settings/presentation/providers/settings_providers.dart';
import 'router/app_router.dart';

/// Root widget wiring Riverpod, Material 3 theming, and GoRouter.
class GedApp extends ConsumerWidget {
  const GedApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final profileAsync = ref.watch(userProfileProvider);

    // Ensure local storage directories are initialized at startup.
    ref.watch(storageDirectoriesProvider);

    // Avoid flashing Home before local SQLite resolves onboarding status.
    if (profileAsync.isLoading && !profileAsync.hasValue) {
      return MaterialApp(
        title: 'VeloLeaf',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        home: const Scaffold(body: SizedBox.shrink()),
      );
    }

    return MaterialApp.router(
      title: 'VeloLeaf',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

