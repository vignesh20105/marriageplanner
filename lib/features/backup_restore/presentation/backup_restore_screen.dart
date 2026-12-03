import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/core/widgets/confirm_dialog.dart';
import 'package:marriageplanner/core/widgets/feedback_helpers.dart';
import 'package:marriageplanner/features/backup_restore/application/backup_restore_provider.dart';

/// Screen for creating and restoring offline local backups.
class BackupRestoreScreen extends ConsumerStatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  ConsumerState<BackupRestoreScreen> createState() =>
      _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends ConsumerState<BackupRestoreScreen> {
  bool _isBusy = false;

  Future<void> _createBackup() async {
    setState(() => _isBusy = true);
    try {
      final created = await ref
          .read(jsonBackupServiceProvider)
          .createLocalBackup();
      if (!mounted) return;
      if (created) {
        showSuccessSnackBar(context, 'Local backup saved.');
      }
    } on AppFailure catch (failure) {
      if (mounted) showErrorSnackBar(context, failure.message);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _restoreBackup() async {
    setState(() => _isBusy = true);
    try {
      final service = ref.read(jsonBackupServiceProvider);
      final validated = await service.pickAndValidateBackup();
      if (validated == null || !mounted) return;

      final confirmed = await showConfirmDialog(
        context,
        title: 'Restore Backup',
        message:
            'Restoring this backup will replace all current expenses, '
            'categories, invitation members, tasks, and appearance settings. '
            'Continue?',
        confirmLabel: 'Restore',
        isDestructive: true,
      );
      if (!confirmed || !mounted) return;

      await service.restoreValidatedBackup(validated);
      if (mounted) {
        showSuccessSnackBar(context, 'Backup restored successfully.');
      }
    } on AppFailure catch (failure) {
      if (mounted) showErrorSnackBar(context, failure.message);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Backup and Restore')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Create Local Backup',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Export all expenses, categories, invitation members, '
                    'tasks, and appearance settings to a local JSON file.',
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _isBusy ? null : _createBackup,
                    icon: const Icon(Icons.download_outlined),
                    label: const Text('Create Backup'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Restore Backup',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Select a previously created Marriage Planner backup file. '
                    'The file is validated before replacing existing data.',
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _isBusy ? null : _restoreBackup,
                    icon: const Icon(Icons.upload_file_outlined),
                    label: const Text('Restore Backup'),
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
