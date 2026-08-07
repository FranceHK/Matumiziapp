import 'package:lottie/lottie.dart';

/// Decoder for `.lottie` (dotLottie) assets.
///
/// The package's default zip decoder grabs the *first* `.json` entry, which in
/// a dotLottie archive is `manifest.json` — that has no frames, so parsing
/// blows up on `startFrame != endFrame`. This picks the real animation JSON
/// under `animations/` instead.
Future<LottieComposition?> dotLottieDecoder(List<int> bytes) {
  return LottieComposition.decodeZip(
    bytes,
    filePicker: (files) {
      for (final file in files) {
        final name = file.name;
        if (name.endsWith('.json') && !name.endsWith('manifest.json')) {
          return file;
        }
      }
      return null;
    },
  );
}
