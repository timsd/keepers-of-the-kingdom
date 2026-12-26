import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';
import 'intro_timeline.dart';

/// Layered audio engine for the entrance cinematic:
/// - Main score bed (`keepers_entrance_score_sketch.wav`), usable as the master clock.
/// - Preloaded pool of 11 discrete SFX WAVs with pitch-stepping support.
/// - Voiceover playback (optional recorded `vo_01..vo_05` assets, with `flutter_tts` fallback).
class IntroAudioEngine {
  IntroAudioEngine({
    required this.soundEnabled,
    required this.kidsVolumeLimit,
  });

  final bool soundEnabled;
  final bool kidsVolumeLimit;

  final AudioPlayer _scorePlayer = AudioPlayer();
  final List<Timer> _preloadTimers = [];

  Future<T> _racePreloadTimeout<T>(Future<T> future) {
    final c = Completer<T>();
    final t = Timer(const Duration(seconds: 2), () {
      if (!c.isCompleted) c.completeError(TimeoutException('preload'));
    });
    _preloadTimers.add(t);
    future.then((v) {
      t.cancel();
      if (!c.isCompleted) c.complete(v);
    }, onError: (Object e, StackTrace st) {
      t.cancel();
      if (!c.isCompleted) c.completeError(e, st);
    });
    return c.future;
  }
  final Map<String, AudioPlayer> _sfxPlayers = {};
  final Map<int, AudioPlayer> _voicePlayers = {};
  final FlutterTts _tts = FlutterTts();

  bool _scoreLoaded = false;
  bool _disposed = false;
  bool? _lastDucked;
  final Set<String> _firedSfx = {};
  final Set<int> _firedVoice = {};

  double get _maxGain => kidsVolumeLimit ? 0.70 : 1.0;

  AudioPlayer get scorePlayer => _scorePlayer;
  bool get hasMasterAudioClock => soundEnabled && _scoreLoaded;

  Future<void> preload() async {
    if (!soundEnabled) return;
    try {
      await _racePreloadTimeout(
        _scorePlayer.setAsset('assets/audio/keepers_entrance_score_sketch.wav'),
      );
      await _scorePlayer.setLoopMode(LoopMode.one);
      await _scorePlayer.setVolume(0.68 * _maxGain);
      _scoreLoaded = true;
    } catch (e) {
      debugPrint('Score preload failed, running visual clock fallback: $e');
      _scoreLoaded = false;
    }

    const sfxAssets = [
      'assets/audio/sfx_taiko_hit.wav',
      'assets/audio/sfx_whoosh_up.wav',
      'assets/audio/sfx_whoosh_down.wav',
      'assets/audio/sfx_shatter_truth.wav',
      'assets/audio/sfx_armor_lock.wav',
      'assets/audio/sfx_portal_tick.wav',
      'assets/audio/sfx_shield_ring.wav',
      'assets/audio/sfx_title_slam.wav',
      'assets/audio/sfx_victory_fanfare.wav',
      'assets/audio/sfx_armor_equip_set.wav',
      'assets/audio/sfx_ui_chime.wav',
    ];

    // Preload SFX & VO in parallel with short timeout so the cinematic never freezes on boot.
    await Future.wait([
      for (final asset in sfxAssets)
        () async {
          final p = AudioPlayer();
          try {
            await _racePreloadTimeout(p.setAsset(asset));
            await p.setVolume(0.85 * _maxGain);
            _sfxPlayers[asset] = p;
          } catch (_) {
            await p.dispose();
          }
        }(),
      for (int i = 1; i <= 5; i++)
        () async {
          final asset = 'assets/audio/vo_0$i.wav';
          final vp = AudioPlayer();
          try {
            await _racePreloadTimeout(vp.setAsset(asset));
            await vp.setVolume(0.95 * _maxGain);
            _voicePlayers[i] = vp;
          } catch (_) {
            await vp.dispose();
          }
        }(),
    ]);

    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.46);
      await _tts.setPitch(0.92);
      await _tts.setVolume(0.95 * _maxGain);
    } catch (_) {}
  }

  Future<void> startScore() async {
    if (!hasMasterAudioClock || _disposed) return;
    try {
      await _scorePlayer.seek(Duration.zero);
      // Do NOT await play(): in just_audio with LoopMode.one, play() never completes!
      unawaited(_scorePlayer.play());
    } catch (_) {}
  }

  Future<void> stopAll() async {
    try {
      await _scorePlayer.stop();
      for (final vp in _voicePlayers.values) {
        await vp.stop();
      }
      await _tts.stop();
    } catch (_) {}
  }

  Future<void> fadeOutScore() async {
    if (!_scoreLoaded || _disposed) return;
    try {
      await _scorePlayer.setVolume(0.25 * _maxGain);
      await Future<void>.delayed(const Duration(milliseconds: 220));
      await _scorePlayer.stop();
    } catch (_) {}
  }

  void resetCuesFrom(double t) {
    _firedSfx.removeWhere((id) {
      final cue = IntroTimeline.sfxCues.where((c) => c.id == id).firstOrNull;
      return cue == null || cue.timeSec >= t;
    });
    _firedVoice.removeWhere((idx) {
      final cue = IntroTimeline.voiceCues.where((c) => c.index == idx).firstOrNull;
      return cue == null || cue.startSec >= t;
    });
  }

  void processCuesAt(double t, {required bool reduceFlashing}) {
    if (_disposed) return;

    for (final cue in IntroTimeline.sfxCues) {
      if (t >= cue.timeSec && !_firedSfx.contains(cue.id)) {
        _firedSfx.add(cue.id);
        if (!reduceFlashing) {
          if (cue.hapticMedium) {
            HapticFeedback.mediumImpact();
          } else if (cue.hapticLight) {
            HapticFeedback.lightImpact();
          }
        }
        _playSfx(cue.asset, pitch: cue.pitch);
      }
    }

    final voice = IntroTimeline.activeVoiceCueAt(t);
    final shouldDuck = voice != null;
    if (_scoreLoaded && soundEnabled && _lastDucked != shouldDuck) {
      _lastDucked = shouldDuck;
      final targetVol = (shouldDuck ? 0.42 : 0.68) * _maxGain;
      _scorePlayer.setVolume(targetVol);
    }

    if (voice != null && !_firedVoice.contains(voice.index)) {
      _firedVoice.add(voice.index);
      _playVoice(voice.index, voice.text);
    }
  }

  Future<void> playEquipSet() =>
      _playSfx('assets/audio/sfx_armor_equip_set.wav', pitch: 1.0);

  Future<void> playUiChime() =>
      _playSfx('assets/audio/sfx_ui_chime.wav', pitch: 1.0);

  Future<void> _playSfx(String asset, {double pitch = 1.0}) async {
    if (!soundEnabled || _disposed) return;
    final p = _sfxPlayers[asset];
    if (p == null) return;
    try {
      await p.setSpeed(pitch);
      await p.seek(Duration.zero);
      unawaited(p.play());
    } catch (_) {}
  }

  Future<void> _playVoice(int index, String fallbackText) async {
    if (!soundEnabled || _disposed) return;
    for (final other in _voicePlayers.entries) {
      if (other.key != index) {
        try {
          await other.value.stop();
        } catch (_) {}
      }
    }
    final vp = _voicePlayers[index];
    if (vp != null) {
      try {
        await vp.seek(Duration.zero);
        unawaited(vp.play());
        return;
      } catch (_) {}
    }
    await _speakLine(fallbackText);
  }

  Future<void> _speakLine(String text) async {
    if (!soundEnabled || _disposed) return;
    try {
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> dispose() async {
    _disposed = true;
    for (final t in _preloadTimers) {
      t.cancel();
    }
    _preloadTimers.clear();
    await _scorePlayer.dispose();
    for (final p in _sfxPlayers.values) {
      await p.dispose();
    }
    for (final vp in _voicePlayers.values) {
      await vp.dispose();
    }
    _voicePlayers.clear();
    _sfxPlayers.clear();
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
