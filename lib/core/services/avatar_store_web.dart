import 'dart:typed_data';

import 'package:flutter/widgets.dart';

/// Web has no durable filesystem for a picked photo, so the profile card
/// simply falls back to the user's initials there.
class AvatarStore {
  const AvatarStore();

  bool exists(String path) => false;

  Future<String> save(Uint8List bytes) async => '';

  Future<void> delete(String path) async {}

  ImageProvider provider(String path) => MemoryImage(Uint8List(0));
}
