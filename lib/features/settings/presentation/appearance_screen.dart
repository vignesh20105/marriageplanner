import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/core/widgets/feedback_helpers.dart';
import 'package:marriageplanner/features/settings/application/theme_mode_provider.dart';

/// Appearance settings allowing Light Mode, Dark Mode, or System Default.
class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  Future<void> _updateThemeMode(
    BuildContext context,
    WidgetRef ref,
    ThemeMode? mode,
  ) async {
    if (mode == null) return;
    try {
      await ref.read(themeModeControllerProvider).setThemeMode(mode);
    } on AppFailure catch (failure) {
      if (context.mounted) showErrorSnackBar(context, failure.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMode =
        ref.watch(themeModeStreamProvider).value ?? ThemeMode.system;

    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: RadioGroup<ThemeMode>(
              groupValue: currentMode,
              onChanged: (mode) => _updateThemeMode(context, ref, mode),
              child: const Column(
                children: [
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.light,
                    title: Text('Light Mode'),
                  ),
                  Divider(height: 1),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.dark,
                    title: Text('Dark Mode'),
                  ),
                  Divider(height: 1),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.system,
                    title: Text('System Default'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
