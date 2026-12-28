import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

final AudioCache _kPackageAssets = AudioCache(prefix: '');

/// App-level short UI sounds (does not depend on `app_swipe_refresh`).
class SoundManager {
  SoundManager._forInstance(this.defaultVolume) {
    _player = AudioPlayer()..audioCache = _kPackageAssets;
  }

  SoundManager._forSharedUi() : defaultVolume = 0.02 {
    _player = AudioPlayer()..audioCache = _kPackageAssets;
  }

  factory SoundManager({double volume = 0.02}) =>
      SoundManager._forInstance(volume);

  late final AudioPlayer _player;

  double defaultVolume;

  Future<void> _prepare({required double volume}) async {
    try {
      await _player.setVolume(volume.clamp(0.0, 1.0));
    } catch (_) {}
    try {
      await _player.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            contentType: .sonification,
            usageType: .assistanceSonification,
            audioFocus: .none,
          ),
        ),
      );
    } catch (_) {}
    try {
      await _player.setPlayerMode(.lowLatency);
    } catch (_) {
      try {
        await _player.setPlayerMode(.mediaPlayer);
      } catch (_) {}
    }
  }

  Future<void> play(String assetPath, {double? volume}) async {
    if (kIsWeb) return;
    if (assetPath.isEmpty) return;
    final v = (volume ?? defaultVolume).clamp(0.0, 1.0);
    try {
      await _prepare(volume: v);
      await _player.stop();
      await _player.play(AssetSource(assetPath));
    } catch (e, st) {
      debugPrint('SoundManager: $e\n$st');
    }
  }

  Future<void> dispose() async {
    await _player.dispose();
  }

  static SoundManager? _sharedUi;

  static SoundManager get _ui {
    _sharedUi ??= SoundManager._forSharedUi();
    return _sharedUi!;
  }

  static Future<void> playUiSound(String assetPath, {double volume = 0.02}) =>
      _ui.play(assetPath, volume: volume);
}
