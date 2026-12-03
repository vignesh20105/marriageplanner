import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:marriageplanner/routing/app_router.dart';

/// Settings screen exposing Appearance, Reports, and Backup and Restore.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: const Text('Appearance'),
                  subtitle: const Text('Light Mode, Dark Mode, System Default'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.appearance),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.assessment_outlined),
                  title: const Text('Reports'),
                  subtitle: const Text(
                    'Total expenses, categories, and invitation status',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.reports),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: const Text('Backup and Restore'),
                  subtitle: const Text('Offline local data backup and restore'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.backupRestore),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
