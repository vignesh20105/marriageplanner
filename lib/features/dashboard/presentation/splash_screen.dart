import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:marriageplanner/core/constants/app_constants.dart';
import 'package:marriageplanner/routing/app_router.dart';
import 'package:marriageplanner/theme/app_theme.dart';

/// Controls how long [SplashScreen] displays before transitioning to Home.
/// Overridden to [Duration.zero] in widget tests when needed.
final splashDurationProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 1200),
);

/// Branded startup splash screen displaying the Marriage Planner logo.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final delay = ref.read(splashDurationProvider);
    _timer = Timer(delay, () {
      if (mounted) {
        context.go(AppRoutes.home);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.splashBackground,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Image.asset(
              AppConstants.appLogoAsset,
              width: 240,
              height: 240,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
