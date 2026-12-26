import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';

/// Shared non-blocking SFX + Scripture TTS engine across all Keepers screens & 15 games.
class KeeperSfx {
  KeeperSfx._();
  static final KeeperSfx instance = KeeperSfx._();

  final Map<String, AudioPlayer> _players = {};
  final FlutterTts _tts = FlutterTts();
  bool _ttsReady = false;
  bool soundEnabled = true;
  bool kidsVolumeLimit = true;

  double get _gain => kidsVolumeLimit ? 0.68 : 0.95;

  void setEnabled(bool enabled) => soundEnabled = enabled;

  void configure({required bool sound, required bool kidsLimit}) {
    soundEnabled = sound;
    kidsVolumeLimit = kidsLimit;
  }

  Future<void> _play(String asset, {double speed = 1.0}) async {
    if (!soundEnabled) return;
    try {
      var p = _players[asset];
      if (p == null) {
        p = AudioPlayer();
        await p.setAsset(asset);
        _players[asset] = p;
      }
      await p.setVolume(_gain);
      await p.setSpeed(speed);
      await p.seek(Duration.zero);
      unawaited(p.play());
    } catch (e) {
      debugPrint('[KeeperSfx] play skipped ($asset): $e');
    }
  }

  void chime() => unawaited(_play('assets/audio/sfx_ui_chime.wav'));
  void lock() => unawaited(_play('assets/audio/sfx_armor_lock.wav'));
  void tick([double speed = 1.0]) =>
      unawaited(_play('assets/audio/sfx_portal_tick.wav', speed: speed));
  void whooshUp() => unawaited(_play('assets/audio/sfx_whoosh_up.wav'));
  void whooshDown() => unawaited(_play('assets/audio/sfx_whoosh_down.wav'));
  void shatter() => unawaited(_play('assets/audio/sfx_shatter_truth.wav'));
  void shieldRing() => unawaited(_play('assets/audio/sfx_shield_ring.wav'));
  void taiko() => unawaited(_play('assets/audio/sfx_taiko_hit.wav'));
  void titleSlam() => unawaited(_play('assets/audio/sfx_title_slam.wav'));
  void victory() => unawaited(_play('assets/audio/sfx_victory_fanfare.wav'));
  void armorSet() => unawaited(_play('assets/audio/sfx_armor_equip_set.wav'));

  Future<void> speakVerse(String text) async {
    if (!soundEnabled) return;
    try {
      if (!_ttsReady) {
        await _tts.setLanguage('en-US');
        await _tts.setSpeechRate(0.46);
        await _tts.setPitch(0.96);
        _ttsReady = true;
      }
      await _tts.setVolume(_gain);
      await _tts.stop();
      await _tts.speak(text);
    } catch (e) {
      debugPrint('[KeeperSfx] TTS skipped: $e');
    }
  }

  Future<void> stopSpeech() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
