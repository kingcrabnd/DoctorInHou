import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:doctor_in_hou/core/config/app_config.dart';
import 'package:doctor_in_hou/core/router/route_paths.dart';
import 'package:doctor_in_hou/core/widgets/app_scaffold.dart';
import 'package:doctor_in_hou/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:doctor_in_hou/features/auth/views/login_screen.dart';
import 'package:doctor_in_hou/features/home/views/home_screen.dart';
import 'package:doctor_in_hou/features/home/views/item_detail_screen.dart';
import 'package:doctor_in_hou/features/settings/views/settings_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

/// Bridges Riverpod auth changes into [GoRouter.refreshListenable] without
/// rebuilding the router instance on every state emission.
class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final config = ref.watch(appConfigProvider);
  final refreshNotifier = _RouterRefreshNotifier();

  ref
    ..listen<AuthState>(
      authViewModelProvider,
      (previous, next) {
        if (previous?.isAuthenticated != next.isAuthenticated ||
            previous?.isInitialized != next.isInitialized) {
          refreshNotifier.refresh();
        }
      },
    )
    ..onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RoutePaths.home,
    debugLogDiagnostics: config.enableLogging,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authViewModelProvider);
      final isLoggingIn = state.matchedLocation == RoutePaths.login;

      if (!authState.isAuthenticated) {
        return isLoggingIn ? null : RoutePaths.login;
      }

      if (isLoggingIn) {
        return RoutePaths.home;
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: RoutePaths.login,
        name: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppScaffold(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RoutePaths.home,
                name: RouteNames.home,
                builder: (context, state) => const HomeScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: RoutePaths.itemDetail,
                    name: RouteNames.itemDetail,
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) {
                      final id = state.pathParameters['id'] ?? '';
                      return ItemDetailScreen(itemId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RoutePaths.settings,
                name: RouteNames.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
