/// Storage for the profile photo the user picks from their device.
///
/// Split by platform: the real implementation needs `dart:io`, which web
/// builds (used for UI previews) cannot compile.
library;

export 'avatar_store_io.dart'
    if (dart.library.js_interop) 'avatar_store_web.dart';
