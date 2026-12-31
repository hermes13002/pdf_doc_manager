import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/documents/presentation/screens/documents_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/pdf_editor/presentation/screens/pdf_editor_screen.dart';
import '../../features/pdf_viewer/presentation/screens/pdf_viewer_screen.dart';
import '../../features/personal_profile/presentation/providers/user_profile_providers.dart';
import '../../features/personal_profile/presentation/screens/my_info_screen.dart';
import '../../features/personal_profile/presentation/screens/welcome_setup_screen.dart';
import '../../features/recipients/presentation/screens/contacts_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/sharing/presentation/screens/sharing_screen.dart';
import '../../features/signatures/presentation/screens/signatures_screen.dart';
import 'app_routes.dart';
import 'scaffold_with_nav_bar.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Provides the application's [GoRouter] instance.
///
/// Uses a [ValueNotifier] + `refreshListenable` so first-launch onboarding
/// redirects cleanly without ever recreating the router or resetting navigation.
final appRouterProvider = Provider<GoRouter>((ref) {
  final onboardingDone = ValueNotifier<bool?>(
    ref.read(userProfileProvider).value?.onboardingCompleted,
  );
  ref.onDispose(onboardingDone.dispose);

  ref.listen(userProfileProvider, (_, next) {
    final value = next.value;
    if (value != null && onboardingDone.value != value.onboardingCompleted) {
      onboardingDone.value = value.onboardingCompleted;
    }
  });

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.home,
    refreshListenable: onboardingDone,
    redirect: (context, state) {
      final done = onboardingDone.value;
      final isWelcome = state.matchedLocation == AppRoutes.welcome;
      if (done == null) {
        return null;
      }
      if (!done && !isWelcome) {
        return AppRoutes.welcome;
      }
      if (done && isWelcome) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeSetupScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ScaffoldWithNavBar(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.documents,
                builder: (context, state) => const DocumentsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.contacts,
                builder: (context, state) => const ContactsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.signatures,
        builder: (context, state) => const SignaturesScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.myInfo,
        builder: (context, state) => const MyInfoScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.pdfViewer,
        builder: (context, state) {
          final documentId = state.uri.queryParameters['id'];
          return PdfViewerScreen(documentId: documentId);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.pdfEditor,
        builder: (context, state) {
          final documentId = state.uri.queryParameters['id'];
          final startGuided = state.uri.queryParameters['guided'] == '1';
          return PdfEditorScreen(
            documentId: documentId,
            startGuided: startGuided,
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.sharing,
        builder: (context, state) => const SharingScreen(),
      ),
    ],
  );
});

