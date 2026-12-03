import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marriageplanner/features/settings/application/theme_mode_provider.dart';
import 'package:marriageplanner/routing/app_router.dart';
import 'package:marriageplanner/theme/app_theme.dart';

/// Root Material 3 widget wired with Riverpod theme mode and GoRouter.
class MarriagePlannerApp extends ConsumerWidget {
  const MarriagePlannerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode =
        ref.watch(themeModeStreamProvider).value ?? ThemeMode.system;

    return MaterialApp.router(
      title: 'Marriage Planner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
