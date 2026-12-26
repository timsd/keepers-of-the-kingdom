import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/brand/keepers_logo_crest.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/keeper_colors.dart';
import '../../../data/models/armor_piece.dart';
import 'intro_audio.dart';
import 'intro_timeline.dart';
import 'scenes/cinematic_painters.dart';

class IntroCinematicScreen extends ConsumerStatefulWidget {
  const IntroCinematicScreen({super.key, this.isReplay = false});
  final bool isReplay;

  @override
  ConsumerState<IntroCinematicScreen> createState() =>
      _IntroCinematicScreenState();
}

class _IntroCinematicScreenState extends ConsumerState<IntroCinematicScreen>
    with TickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (IntroTimeline.totalDurationSec * 1000).round()),
  );
  late final AnimationController _idlePulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  late final IntroAudioEngine _audio;
  StreamSubscription<Duration>? _audioPosSub;
  double _t = 0.0;
  bool _inIdleLoop = false;
  bool _equipping = false;

  @override
  void initState() {
    super.initState();
    final appState = ref.read(appStateProvider);
    _audio = IntroAudioEngine(
      soundEnabled: appState.soundEnabled,
      kidsVolumeLimit: appState.kidsVolumeLimit,
    );
    _clock.addListener(_onControllerTick);
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    if (!mounted) return;
    final appState = ref.read(appStateProvider);
    final reduceMotion =
        appState.reduceFlashing || MediaQuery.disableAnimationsOf(context);

    if (reduceMotion) {
      // Static title card in reduced-motion / reduce-flashing mode.
      _setTime(IntroTimeline.pressStartSec);
      return;
    }

    // Start the 46s visual timeline immediately so the intro animation NEVER
    // stalls waiting on Android audio codecs or asset preloads.
    _clock.forward().whenComplete(() {
      if (mounted && !_inIdleLoop) {
        _enterIdleLoop();
      }
    });

    // Preload score/SFX/VO asynchronously and launch background score non-blocking.
    unawaited(() async {
      await _audio.preload();
      if (!mounted || _inIdleLoop) return;
      if (_audio.hasMasterAudioClock) {
        unawaited(_audio.startScore());
      }
    }());
  }

  void _onControllerTick() {
    if (_inIdleLoop) {
      final loopT = IntroTimeline.idleLoopStartSec +
          _idlePulse.value *
              (IntroTimeline.idleLoopEndSec - IntroTimeline.idleLoopStartSec);
      _setTime(loopT);
      return;
    }
    _setTime(_clock.value * IntroTimeline.totalDurationSec);
  }

  void _setTime(double sec) {
    final clamped = sec.clamp(0.0, IntroTimeline.totalDurationSec);
    final appState = ref.read(appStateProvider);
    _audio.processCuesAt(clamped, reduceFlashing: appState.reduceFlashing);
    if (mounted) {
      setState(() => _t = clamped);
    }
  }

  void _enterIdleLoop() {
    if (_inIdleLoop) return;
    _inIdleLoop = true;
    _idlePulse.addListener(_onControllerTick);
  }

  void _skipToTitle() {
    _enterIdleLoop();
    _setTime(IntroTimeline.pressStartSec);
    unawaited(_audio.stopAll());
  }

  Future<void> _onPressStart() async {
    if (_equipping) return;
    setState(() => _equipping = true);
    await _audio.playEquipSet();
    await _audio.fadeOutScore();
    await ref.read(appStateProvider.notifier).markIntroSeen();
    if (!mounted) return;
    context.go(widget.isReplay ? '/armory' : '/today');
  }

  @override
  void dispose() {
    _audioPosSub?.cancel();
    _clock.dispose();
    _idlePulse.dispose();
    _audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final activeScene = IntroTimeline.sceneIndexAt(_t);
    final voiceCue = IntroTimeline.activeVoiceCueAt(_t);
    final showStart = _t >= IntroTimeline.pressStartSec;

    return Semantics(
      label:
          'Keepers of the Kingdom entrance cinematic showing the Armor of God and fifteen trials.',
      child: Scaffold(
        backgroundColor: KeeperColors.deepSky,
        body: SafeArea(
          child: Center(
            child: AspectRatio(
              aspectRatio: 9 / 16,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RepaintBoundary(
                    child: CustomPaint(
                      painter: EntranceCinematicPainter(
                        t: _t,
                        reduceFlashing: appState.reduceFlashing,
                        forgedArmor: appState.forgedArmor,
                        lieTruthTrio: appState.activeLieTruthTrio,
                      ),
                    ),
                  ),
                  // Title crest built from app_icon_1024.png in Scene 7 & 8.
                  if (_t >= IntroTimeline.titleSlamSec)
                    Align(
                      alignment: const Alignment(0, -0.24),
                      child: KeepersLogoCrest(
                        progress: seg(_t, IntroTimeline.titleSlamSec, 26.0),
                        size: 230,
                      ),
                    ),
                  // Top HUD: 8 scene dots + always-visible 44dp Skip button.
                  Positioned(
                    top: 10,
                    left: 12,
                    right: 12,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: List.generate(
                            IntroTimeline.scenes.length,
                            (i) => Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i <= activeScene
                                    ? KeeperColors.lampGold
                                    : KeeperColors.lampGold
                                        .withValues(alpha: 0.25),
                              ),
                            ),
                          ),
                        ),
                        if (!showStart)
                          SizedBox(
                            height: 44,
                            child: TextButton(
                              onPressed: _skipToTitle,
                              style: TextButton.styleFrom(
                                backgroundColor:
                                    KeeperColors.midnight.withValues(alpha: 0.72),
                                foregroundColor: KeeperColors.paleGold,
                                side: BorderSide(
                                  color: KeeperColors.lampGold
                                      .withValues(alpha: 0.5),
                                ),
                                shape: const StadiumBorder(),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                              ),
                              child: const Text(
                                'Skip',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  // Voiceover captions.
                  if (voiceCue != null)
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 42,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: KeeperColors.outline.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          voiceCue.text,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ),
                  // Title screen: 6 armor dots + PRESS START TO EQUIP.
                  if (showStart)
                    Positioned(
                      left: 24,
                      right: 24,
                      bottom: 24,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: ArmorPieceId.values.map((id) {
                              final forged = appState.forgedArmor.contains(id);
                              return Container(
                                width: 14,
                                height: 14,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: forged
                                      ? KeeperColors.lampGold
                                      : KeeperColors.midnight,
                                  border: Border.all(
                                    color: KeeperColors.lampGold,
                                    width: 2,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                          AnimatedBuilder(
                            animation: _idlePulse,
                            builder: (context, child) {
                              final glow = 0.35 + 0.35 * _idlePulse.value;
                              return DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(999),
                                  boxShadow: [
                                    BoxShadow(
                                      color: KeeperColors.lampGold
                                          .withValues(alpha: glow),
                                      blurRadius: 22,
                                    ),
                                  ],
                                ),
                                child: child,
                              );
                            },
                            child: SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: FilledButton(
                                onPressed: _equipping ? null : _onPressStart,
                                style: FilledButton.styleFrom(
                                  backgroundColor: KeeperColors.shieldTop,
                                  foregroundColor: KeeperColors.paleGold,
                                  side: const BorderSide(
                                    color: KeeperColors.lampGold,
                                    width: 2.5,
                                  ),
                                  shape: const StadiumBorder(),
                                ),
                                child: Text(
                                  _equipping
                                      ? 'EQUIPPING ARMOR...'
                                      : 'PRESS START TO EQUIP',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.5,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
