import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// [AudioPlayer] uses [AudioCache.prefix] `''` + bundle path
/// `packages/<pkg>/assets/...`.
final AudioCache _kSwipePackageAssets = AudioCache(prefix: '');

/// One-shot channel for pull-to-refresh sounds (not exported).
class SwipeRefreshSoundChannel {
  SwipeRefreshSoundChannel(this.defaultVolume) {
    _player = AudioPlayer()..audioCache = _kSwipePackageAssets;
  }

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
      debugPrint('SwipeRefreshSoundChannel: $e\n$st');
    }
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}
