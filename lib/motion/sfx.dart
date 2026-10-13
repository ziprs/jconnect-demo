import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Efek suara + haptic. [enabled] diatur dari pengaturan petugas (DemoStore.soundOn).
class Sfx {
  static bool enabled = true;

  /// Dipaksa diam (dipakai test; plugin audio tidak tersedia di test).
  static bool forceMute = false;
  static final Map<String, AudioPlayer> _players = {};

  static Future<void> _play(String file, {double volume = 1}) async {
    if (!enabled || forceMute) return;
    try {
      final p = _players.putIfAbsent(file, () => AudioPlayer()..setPlayerMode(PlayerMode.lowLatency));
      await p.stop();
      await p.play(AssetSource('sounds/$file'), volume: volume);
    } catch (e) {
      debugPrint('Sfx gagal: $e');
    }
  }

  static void tap() => _play('tap.wav', volume: .35);
  static void unlock() => _play('unlock.wav', volume: .7);

  static void success() {
    _play('success.wav');
    if (!forceMute) HapticFeedback.heavyImpact();
  }
}
