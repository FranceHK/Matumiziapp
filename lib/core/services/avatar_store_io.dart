import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

/// Keeps the profile photo in the app's documents directory.
///
/// The picker hands back a file in an OS cache that can be cleared at any
/// time, so the bytes are copied somewhere durable instead of referenced.
class AvatarStore {
  const AvatarStore();

  bool exists(String path) => path.isNotEmpty && File(path).existsSync();

  /// Writes [bytes] under a fresh timestamped name and returns its path.
  /// The name changes every time so Flutter's path-keyed image cache can't
  /// hand back the previous photo.
  Future<String> save(Uint8List bytes) async {
    final dir = await getApplicationDocumentsDirectory();
    final path =
        '${dir.path}/profile_avatar_'
        '${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(path).writeAsBytes(bytes, flush: true);
    return path;
  }

  /// Best-effort cleanup of a replaced photo; failure here is harmless.
  Future<void> delete(String path) async {
    if (path.isEmpty) return;
    try {
      final file = File(path);
      if (file.existsSync()) await file.delete();
    } catch (_) {}
  }

  ImageProvider provider(String path) => FileImage(File(path));
}
