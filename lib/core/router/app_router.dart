import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:doctor_in_hou/core/config/app_config.dart';
import 'package:doctor_in_hou/core/router/route_paths.dart';
import 'package:doctor_in_hou/core/widgets/app_scaffold.dart';
import 'package:doctor_in_hou/features/appointments/views/appointment_detail_screen.dart';
import 'package:doctor_in_hou/features/appointments/views/explore_appointments_screen.dart';
import 'package:doctor_in_hou/features/appointments/views/notifications_screen.dart';
import 'package:doctor_in_hou/features/appointments/views/share_appointment_screen.dart';
import 'package:doctor_in_hou/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:doctor_in_hou/features/auth/views/login_screen.dart';
import 'package:doctor_in_hou/features/home/views/home_screen.dart';
import 'package:doctor_in_hou/features/messages/views/chat_screen.dart';
import 'package:doctor_in_hou/features/messages/views/messages_screen.dart';
import 'package:doctor_in_hou/features/profile/views/profile_screen.dart';
import 'package:doctor_in_hou/features/schedule/views/my_schedule_screen.dart';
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
      GoRoute(
        path: RoutePaths.shareAppointment,
        name: RouteNames.shareAppointment,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ShareAppointmentScreen(),
      ),
      GoRoute(
        path: RoutePaths.appointmentDetail,
        name: RouteNames.appointmentDetail,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return AppointmentDetailScreen(appointmentId: id);
        },
      ),
      GoRoute(
        path: RoutePaths.chatDetail,
        name: RouteNames.chatDetail,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return ChatScreen(conversationId: id);
        },
      ),
      GoRoute(
        path: RoutePaths.notifications,
        name: RouteNames.notifications,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: RoutePaths.settings,
        name: RouteNames.settings,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppScaffold(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          // Tab 1: Home Dashboard
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RoutePaths.home,
                name: RouteNames.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          // Tab 2: Explore Cases
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RoutePaths.explore,
                name: RouteNames.explore,
                builder: (context, state) => const ExploreAppointmentsScreen(),
              ),
            ],
          ),
          // Tab 3: My Schedule
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RoutePaths.schedule,
                name: RouteNames.schedule,
                builder: (context, state) => const MyScheduleScreen(),
              ),
            ],
          ),
          // Tab 4: Messages
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RoutePaths.messages,
                name: RouteNames.messages,
                builder: (context, state) => const MessagesScreen(),
              ),
            ],
          ),
          // Tab 5: Doctor Profile
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RoutePaths.profile,
                name: RouteNames.profile,
                builder: (context, state) => const ProfileScreen(),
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
