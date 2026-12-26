import '../../data/models/armor_piece.dart';

class IntroSceneSpec {
  const IntroSceneSpec({
    required this.index,
    required this.name,
    required this.startSec,
    required this.endSec,
  });

  final int index;
  final String name;
  final double startSec;
  final double endSec;
}

class VoiceCue {
  const VoiceCue({
    required this.index,
    required this.startSec,
    required this.endSec,
    required this.text,
  });

  final int index;
  final double startSec;
  final double endSec;
  final String text;
}

class SfxCue {
  const SfxCue({
    required this.id,
    required this.timeSec,
    required this.asset,
    this.pitch = 1.0,
    this.hapticLight = false,
    this.hapticMedium = false,
  });

  final String id;
  final double timeSec;
  final String asset;
  final double pitch;
  final bool hapticLight;
  final bool hapticMedium;
}

class IntroTimeline {
  const IntroTimeline._();

  static const double totalDurationSec = 46.0;
  static const double titleSlamSec = 42.8;
  static const double pressStartSec = 44.8;
  static const double idleLoopStartSec = 45.0;
  static const double idleLoopEndSec = 46.0;

  static const List<IntroSceneSpec> scenes = [
    IntroSceneSpec(index: 0, name: 'The Static', startSec: 0.0, endSec: 3.0),
    IntroSceneSpec(index: 1, name: 'Light Breaks', startSec: 3.0, endSec: 9.5),
    IntroSceneSpec(index: 2, name: 'Lies vs Truth', startSec: 9.5, endSec: 19.2),
    IntroSceneSpec(index: 3, name: 'The Armor', startSec: 19.2, endSec: 26.6),
    IntroSceneSpec(index: 4, name: 'Fifteen Trials', startSec: 26.6, endSec: 34.1),
    IntroSceneSpec(index: 5, name: 'Stand', startSec: 34.1, endSec: 42.8),
    IntroSceneSpec(index: 6, name: 'The Title', startSec: 42.8, endSec: 44.8),
    IntroSceneSpec(index: 7, name: 'Press Start', startSec: 44.8, endSec: 46.0),
  ];

  static const List<VoiceCue> voiceCues = [
    VoiceCue(
      index: 1,
      startSec: 3.1,
      endSec: 9.35,
      text: 'Every day, a battle rages for your heart and mind.',
    ),
    VoiceCue(
      index: 2,
      startSec: 9.65,
      endSec: 19.05,
      text:
          'Not against flesh and blood, but against lies, shadows, and the powers of darkness.',
    ),
    VoiceCue(
      index: 3,
      startSec: 19.35,
      endSec: 26.40,
      text: "You weren't made to retreat. You were made to stand.",
    ),
    VoiceCue(
      index: 4,
      startSec: 26.75,
      endSec: 34.05,
      text: 'Fifteen trials. One unbreakable armor.',
    ),
    VoiceCue(
      index: 5,
      startSec: 34.35,
      endSec: 43.80,
      text:
          'Step into the truth. Take your stand. Become a Keeper of the Kingdom.',
    ),
  ];

  /// Timestamps when each of the 3 Lie cards is struck by truth and shatters.
  static const List<double> lieShatterTimes = [11.5, 14.2, 16.9];

  /// Timestamps when each of the 6 armor pieces locks onto the Keeper.
  static const List<double> armorLockTimes = [
    19.8,
    20.8,
    21.8,
    22.8,
    23.8,
    24.8,
  ];

  static const List<ArmorPieceId> armorOrder = [
    ArmorPieceId.belt,
    ArmorPieceId.breastplate,
    ArmorPieceId.shoes,
    ArmorPieceId.shield,
    ArmorPieceId.helmet,
    ArmorPieceId.sword,
  ];

  /// Timestamps for arrows striking the Shield of Faith in Scene 6.
  static const List<double> shieldImpactTimes = [35.4, 37.6, 39.8];

  static final List<SfxCue> sfxCues = [
    const SfxCue(
      id: 'dawn_taiko',
      timeSec: 3.0,
      asset: 'assets/audio/sfx_taiko_hit.wav',
      hapticLight: true,
    ),
    for (var i = 0; i < lieShatterTimes.length; i++) ...[
      SfxCue(
        id: 'arrow_whoosh_$i',
        timeSec: lieShatterTimes[i] - 0.35,
        asset: 'assets/audio/sfx_whoosh_up.wav',
      ),
      SfxCue(
        id: 'shatter_truth_$i',
        timeSec: lieShatterTimes[i],
        asset: 'assets/audio/sfx_shatter_truth.wav',
        hapticLight: true,
      ),
    ],
    for (var i = 0; i < armorLockTimes.length; i++)
      SfxCue(
        id: 'armor_lock_$i',
        timeSec: armorLockTimes[i],
        asset: 'assets/audio/sfx_armor_lock.wav',
        pitch: 0.96 + i * 0.07,
        hapticLight: true,
      ),
    for (var i = 0; i < 15; i++)
      SfxCue(
        id: 'portal_tick_$i',
        timeSec: 27.0 + i * 0.38,
        asset: 'assets/audio/sfx_portal_tick.wav',
        pitch: 0.85 + i * 0.045,
      ),
    const SfxCue(
      id: 'portal_whoosh',
      timeSec: 33.4,
      asset: 'assets/audio/sfx_whoosh_up.wav',
    ),
    for (var i = 0; i < shieldImpactTimes.length; i++)
      SfxCue(
        id: 'shield_ring_$i',
        timeSec: shieldImpactTimes[i],
        asset: 'assets/audio/sfx_shield_ring.wav',
        hapticLight: true,
      ),
    const SfxCue(
      id: 'title_slam',
      timeSec: titleSlamSec,
      asset: 'assets/audio/sfx_title_slam.wav',
      hapticMedium: true,
    ),
    const SfxCue(
      id: 'title_fanfare',
      timeSec: 43.25,
      asset: 'assets/audio/sfx_victory_fanfare.wav',
    ),
  ];

  static int sceneIndexAt(double t) {
    for (final s in scenes) {
      if (t >= s.startSec && t < s.endSec) return s.index;
    }
    return scenes.last.index;
  }

  static VoiceCue? activeVoiceCueAt(double t) {
    for (final c in voiceCues) {
      if (t >= c.startSec && t <= c.endSec) return c;
    }
    return null;
  }
}
