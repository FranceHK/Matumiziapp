import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/database_provider.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/services/backup_service.dart';
import '../services/backup_api_service.dart';

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(databaseProvider)),
);

/// Server-side state of the user's snapshot. Refreshed after every upload or
/// delete so the Account screen never shows a stale "last backup" line.
final backupStatusProvider = FutureProvider<BackupStatus>(
  (ref) => ref.watch(backupApiServiceProvider).status(),
);

/// Drives the backup/restore actions and reports what happened.
final backupControllerProvider =
    NotifierProvider<BackupController, BackupProgress>(BackupController.new);

/// What the UI needs to know while a backup or restore runs.
class BackupProgress {
  const BackupProgress({this.busy = false, this.action});

  final bool busy;

  /// 'backup' or 'restore' — lets the two buttons show their own spinner.
  final String? action;

  static const BackupProgress idle = BackupProgress();
}

class BackupController extends Notifier<BackupProgress> {
  @override
  BackupProgress build() => BackupProgress.idle;

  /// Uploads a fresh snapshot. Returns a message to show the user.
  Future<String> backUp() async {
    state = const BackupProgress(busy: true, action: 'backup');
    try {
      final snapshot = await ref
          .read(backupServiceProvider)
          .export(ref.read(settingsProvider));
      await ref
          .read(backupApiServiceProvider)
          .upload(
            snapshot,
            deviceName: _deviceName(),
            schemaVersion: BackupService.schemaVersion,
          );
      ref.invalidate(backupStatusProvider);
      final counts = BackupService.summarise(snapshot);
      final records = counts['transactions'] ?? 0;
      return 'Nakala imehifadhiwa — rekodi $records.';
    } finally {
      state = BackupProgress.idle;
    }
  }

  /// Pulls the stored snapshot and replaces local data with it.
  Future<String> restore() async {
    state = const BackupProgress(busy: true, action: 'restore');
    try {
      final snapshot = await ref.read(backupApiServiceProvider).download();
      if (snapshot == null) {
        return 'Hakuna nakala iliyohifadhiwa bado.';
      }
      final settings = await ref.read(backupServiceProvider).restore(snapshot);
      if (settings != null) {
        await ref.read(settingsProvider.notifier).restore(settings);
      }
      final counts = BackupService.summarise(snapshot);
      final records = counts['transactions'] ?? 0;
      return 'Nakala imerejeshwa — rekodi $records.';
    } finally {
      state = BackupProgress.idle;
    }
  }

  Future<void> deleteBackup() async {
    await ref.read(backupApiServiceProvider).delete();
    ref.invalidate(backupStatusProvider);
  }

  String _deviceName() {
    try {
      return Platform.operatingSystem;
    } catch (_) {
      return 'unknown';
    }
  }
}
