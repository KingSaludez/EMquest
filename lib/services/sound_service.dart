import 'package:audioplayers/audioplayers.dart';

import 'store.dart';

/// Short UI sound effects. The settings sheet controls the master switch.
class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  final AudioPlayer _player = AudioPlayer();

  Future<void> play(String name) async {
    if (!AppStore.instance.soundEnabled) return;
    try {
      await _player.stop();
      await _player.play(AssetSource('audio/$name.wav'));
    } catch (_) {
      // Audio is optional; unsupported platforms should not break the UI.
    }
  }

  Future<void> tap() => play('tap');
  Future<void> correct() => play('correct');
  Future<void> wrong() => play('wrong');
  Future<void> unlock() => play('unlock');
  Future<void> complete() => play('complete');
}
