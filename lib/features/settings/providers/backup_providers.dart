import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/providers/database_provider.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/services/backup_service.dart';

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(databaseProvider)),
);

/// Drives the backup/restore actions and reports what happened.
final backupControllerProvider =
    NotifierProvider<BackupController, BackupProgress>(BackupController.new);

/// What the UI needs to know while a backup or restore runs.
class BackupProgress {
  const BackupProgress({this.busy = false, this.action});

  final bool busy;
  final String? action;

  static const BackupProgress idle = BackupProgress();
}

class BackupController extends Notifier<BackupProgress> {
  @override
  BackupProgress build() => BackupProgress.idle;

  /// Exports the snapshot to a JSON file and shares it.
  Future<String> backUp() async {
    state = const BackupProgress(busy: true, action: 'backup');
    try {
      final snapshot = await ref
          .read(backupServiceProvider)
          .export(ref.read(settingsProvider));
      final json = jsonEncode(snapshot);
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/matumizi_backup.json');
      await file.writeAsString(json);
      await Share.shareXFiles([XFile(file.path)], text: 'Nakala ya Matumizi Leo');
      final records = BackupService.summarise(snapshot)['transactions'] ?? 0;
      return 'Nakala imehifadhiwa — rekodi $records.';
    } finally {
      state = BackupProgress.idle;
    }
  }

  /// Reads a JSON file and replaces local data with it.
  Future<String> restoreFromJson(Map<String, dynamic> snapshot) async {
    state = const BackupProgress(busy: true, action: 'restore');
    try {
      final settings = await ref.read(backupServiceProvider).restore(snapshot);
      if (settings != null) {
        await ref.read(settingsProvider.notifier).restore(settings);
      }
      final records = BackupService.summarise(snapshot)['transactions'] ?? 0;
      return 'Nakala imerejeshwa — rekodi $records.';
    } finally {
      state = BackupProgress.idle;
    }
  }
}
