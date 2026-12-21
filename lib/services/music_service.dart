import 'package:audioplayers/audioplayers.dart';

import 'store.dart';

/// Looping background music with a persisted 0-100 volume.
class MusicService {
  MusicService._();
  static final MusicService instance = MusicService._();

  final AudioPlayer _player = AudioPlayer();
  bool _started = false;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(AppStore.instance.musicVolume / 100);
      await _player.play(AssetSource('audio/bg_music.wav'));
    } catch (_) {
      // Autoplay can be blocked on the web until the first user gesture.
      _started = false;
    }
  }

  Future<void> setVolume(double volume) async {
    try {
      await _player.setVolume((volume / 100).clamp(0.0, 1.0));
    } catch (_) {
      // Audio is optional.
    }
  }

  Future<void> stop() async {
    _started = false;
    try {
      await _player.stop();
    } catch (_) {
      // Audio is optional.
    }
  }
}
