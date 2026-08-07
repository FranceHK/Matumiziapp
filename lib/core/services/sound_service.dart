import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/settings_provider.dart';

/// The unlock sounds bundled in `assets/sounds/`, in the order shown to the
/// user. The key is what gets stored in `AppSettings.unlockSound`.
abstract final class UnlockSounds {
  static const options = <({String key, String label, String file})>[
    (key: 'sound1', label: 'Sauti ya 1', file: 'sounds/sound1.mp3'),
    (key: 'sound2', label: 'Sauti ya 2', file: 'sounds/sound2.mp3'),
    (key: 'sound3', label: 'Sauti ya 3', file: 'sounds/sound3.mp3'),
    (key: 'sound4', label: 'Sauti ya 4', file: 'sounds/sound4.mp3'),
    (key: 'sound5', label: 'Sauti ya 5', file: 'sounds/sound5.mp3'),
    (key: 'sound6', label: 'Sauti ya 6', file: 'sounds/sound6.mp3'),
    (key: 'kengere', label: 'Kengere', file: 'sounds/unlock_chime.wav'),
  ];

  static String fileFor(String key) =>
      options.firstWhere((o) => o.key == key, orElse: () => options.first).file;

  static String labelFor(String key) => options
      .firstWhere((o) => o.key == key, orElse: () => options.first)
      .label;
}

/// Plays the app's short UI sounds.
///
/// `SystemSound.play(SystemSoundType.alert)` is a no-op on Android, which is
/// why unlocking used to be silent — this plays a real bundled asset instead.
class SoundService {
  SoundService(this._ref);

  final Ref _ref;
  final AudioPlayer _player = AudioPlayer(playerId: 'smartspend-ui');

  /// Plays the sound the user picked, once, when the app unlocks.
  Future<void> playUnlockSound() async {
    if (!_ref.read(settingsProvider).soundEnabled) return;
    await play(UnlockSounds.fileFor(_ref.read(settingsProvider).unlockSound));
  }

  /// Plays a specific asset — used by the picker to preview each option.
  Future<void> play(String assetPath) async {
    try {
      await _player.stop();
      await _player.play(
        AssetSource(assetPath),
        volume: 1,
        mode: PlayerMode.lowLatency,
      );
    } catch (_) {
      // A missing audio route must never block unlocking.
    }
  }

  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
  }

  void dispose() => _player.dispose();
}

final soundServiceProvider = Provider<SoundService>((ref) {
  final service = SoundService(ref);
  ref.onDispose(service.dispose);
  return service;
});
