import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../../../core/brand/keepers_logo_crest.dart';
import '../../../core/services/keeper_sfx.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/keeper_colors.dart';
import '../../../data/models/verse.dart';
import '../../support/keep_lamp_lit_sheet.dart';

/// 4.5s Victory / Stage-Complete mini-cinematic shown at the end of a game level
/// or stage, featuring the crest stamp, embers, "Take it with you" reflection,
/// and the "Keep the Lamp Lit" CTA.
class StageVictoryOverlay extends ConsumerStatefulWidget {
  const StageVictoryOverlay({
    super.key,
    required this.gameName,
    required this.embersEarned,
    required this.verse,
    required this.onPlayAgain,
    required this.onExitToArmory,
  });

  final String gameName;
  final int embersEarned;
  final Verse verse;
  final VoidCallback onPlayAgain;
  final VoidCallback onExitToArmory;

  @override
  ConsumerState<StageVictoryOverlay> createState() =>
      _StageVictoryOverlayState();
}

class _StageVictoryOverlayState extends ConsumerState<StageVictoryOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  AudioPlayer? _fanfare;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    final state = ref.read(appStateProvider);
    if (!state.reduceFlashing) {
      HapticFeedback.mediumImpact();
    }
    // Start the victory crest & ember celebration immediately so audio codecs
    // can never delay or freeze the visual animation.
    if (mounted) {
      _c.forward();
    }
    if (state.soundEnabled) {
      unawaited(() async {
        try {
          _fanfare = AudioPlayer();
          await _fanfare!.setAsset('assets/audio/sfx_victory_fanfare.wav');
          await _fanfare!.setVolume(state.kidsVolumeLimit ? 0.65 : 0.9);
          unawaited(_fanfare!.play());
        } catch (_) {}
      }());
    }
  }

  @override
  void dispose() {
    _c.dispose();
    _fanfare?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = ref.watch(appStateProvider).reduceFlashing;
    return Scaffold(
      backgroundColor: KeeperColors.midnight,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: 0.28,
            child: Image.asset(
              'assets/art/castle_kingdom_bg.jpg',
              fit: BoxFit.cover,
            ),
          ),
          AnimatedBuilder(
            animation: _c,
            builder: (_, _) => CustomPaint(
              painter: EmberPainter(_c.value, count: reduce ? 10 : 32),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const SizedBox(height: 8),
                Center(
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (_, _) => KeepersLogoCrest(
                      progress: _c.value,
                      size: 132,
                      showTitle: false,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'The watch is done. Well kept!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: KeeperColors.creamGold,
                  ),
                ),
                const SizedBox(height: 8),
                Builder(
                  builder: (_) {
                    final stars = widget.embersEarned >= 35
                        ? 3
                        : widget.embersEarned >= 20
                            ? 2
                            : 1;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        3,
                        (i) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            i < stars
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 32,
                            color: i < stars
                                ? KeeperColors.lampGold
                                : KeeperColors.mist.withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  '${widget.gameName}  •  Score ${widget.embersEarned * 15}  •  +${widget.embersEarned} Embers',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: KeeperColors.ember,
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    'Rank: ${ref.watch(appStateProvider).rankTitle}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: KeeperColors.truthGreen,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'TAKE IT WITH YOU',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.4,
                                color: KeeperColors.lampGold,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: 'Read verse',
                              onPressed: () => KeeperSfx.instance.speakVerse(
                                '${widget.verse.text} ${widget.verse.reference}',
                              ),
                              icon: const Icon(
                                Icons.volume_up_rounded,
                                size: 20,
                                color: KeeperColors.lampGold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '"${widget.verse.text}"',
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.45,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.verse.reference,
                          style: const TextStyle(
                            color: KeeperColors.lampGold,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Divider(height: 20),
                        Text(
                          widget.verse.reflection,
                          style: const TextStyle(
                            color: KeeperColors.mist,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const KeepLampLitBanner(compact: true),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: widget.onPlayAgain,
                        child: const Text('Play Again'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: widget.onExitToArmory,
                        child: const Text('Back to Armory'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
