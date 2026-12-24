import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Plays subtle UI/game sound effects and haptic feedback respecting user settings.
class AudioHapticService {
  final AudioPlayer _player = AudioPlayer();
  bool soundEnabled;
  bool hapticsEnabled;

  AudioHapticService({
    this.soundEnabled = true,
    this.hapticsEnabled = true,
  }) {
    _player.setReleaseMode(ReleaseMode.stop);
  }

  void updatePreferences({required bool sound, required bool haptics}) {
    soundEnabled = sound;
    hapticsEnabled = haptics;
  }

  Future<void> _playAsset(String fileName) async {
    if (!soundEnabled) return;
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/$fileName'), volume: 0.65);
    } catch (_) {
      // Ignore audio errors on unsupported/headless devices
    }
  }

  Future<void> playTap() async {
    if (hapticsEnabled) HapticFeedback.selectionClick();
    await _playAsset('tap.wav');
  }

  Future<void> playTick() async {
    if (hapticsEnabled) HapticFeedback.lightImpact();
    await _playAsset('tick.wav');
  }

  Future<void> playSuccess() async {
    if (hapticsEnabled) HapticFeedback.mediumImpact();
    await _playAsset('success.wav');
  }

  Future<void> playFail() async {
    if (hapticsEnabled) HapticFeedback.heavyImpact();
    await _playAsset('fail.wav');
  }

  Future<void> playCoin() async {
    if (hapticsEnabled) HapticFeedback.lightImpact();
    await _playAsset('coin.wav');
  }

  void dispose() {
    _player.dispose();
  }
}
