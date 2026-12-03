import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:marriageplanner/features/backup_restore/presentation/backup_restore_screen.dart';
import 'package:marriageplanner/features/dashboard/presentation/home_screen.dart';
import 'package:marriageplanner/features/dashboard/presentation/splash_screen.dart';
import 'package:marriageplanner/features/expenses/presentation/categories_screen.dart';
import 'package:marriageplanner/features/expenses/presentation/expenses_screen.dart';
import 'package:marriageplanner/features/invitations/presentation/invitations_screen.dart';
import 'package:marriageplanner/features/reports/presentation/reports_screen.dart';
import 'package:marriageplanner/features/settings/presentation/appearance_screen.dart';
import 'package:marriageplanner/features/settings/presentation/settings_screen.dart';
import 'package:marriageplanner/features/todo/presentation/todos_screen.dart';
import 'package:marriageplanner/routing/main_shell_screen.dart';

/// Named route paths for Marriage Planner.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String home = '/home';
  static const String expenses = '/expenses';
  static const String categories = '/expenses/categories';
  static const String invitations = '/invitations';
  static const String todos = '/todos';
  static const String settings = '/settings';
  static const String appearance = '/settings/appearance';
  static const String reports = '/settings/reports';
  static const String backupRestore = '/settings/backup';
}

/// Builds the [GoRouter] instance for the application or widget tests.
GoRouter createAppRouter({
  String initialLocation = AppRoutes.splash,
  GlobalKey<NavigatorState>? rootNavigatorKey,
}) {
  final rootKey = rootNavigatorKey ?? GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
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
                path: AppRoutes.expenses,
                builder: (context, state) => const ExpensesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.invitations,
                builder: (context, state) => const InvitationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.todos,
                builder: (context, state) => const TodosScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.categories,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const CategoriesScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.appearance,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AppearanceScreen(),
      ),
      GoRoute(
        path: AppRoutes.reports,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: AppRoutes.backupRestore,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const BackupRestoreScreen(),
      ),
    ],
  );
}

/// Provides the application's [GoRouter] instance.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = createAppRouter();
  ref.onDispose(router.dispose);
  return router;
});
