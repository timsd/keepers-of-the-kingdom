import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/keeper_sfx.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/keeper_colors.dart';
import '../../../data/models/game_definition.dart';
import '../../../data/models/verse.dart';
import 'stage_victory_overlay.dart';

class GameSessionHost extends ConsumerStatefulWidget {
  const GameSessionHost({
    super.key,
    required this.game,
    required this.verse,
    required this.howToPlay,
    required this.bodyBuilder,
  });

  final GameDefinition game;
  final Verse verse;
  final String howToPlay;
  final Widget Function(
    BuildContext context,
    void Function(int embersEarned) completeStage,
  ) bodyBuilder;

  @override
  ConsumerState<GameSessionHost> createState() => _GameSessionHostState();
}

class _GameSessionHostState extends ConsumerState<GameSessionHost> {
  bool _completed = false;
  int _embers = 0;
  int _sessionKey = 0;

  Future<void> _onComplete(int embersEarned) async {
    if (_completed) return;
    KeeperSfx.instance.setEnabled(ref.read(appStateProvider).soundEnabled);
    KeeperSfx.instance.victory();
    await ref.read(appStateProvider.notifier).recordStageCompletion(
          embersEarned: embersEarned,
          armorPiece: widget.game.armorPiece,
          gameId: widget.game.id,
          score: embersEarned * 15,
        );
    if (!mounted) return;
    setState(() {
      _completed = true;
      _embers = embersEarned;
    });
  }

  void _playAgain() {
    setState(() {
      _completed = false;
      _embers = 0;
      _sessionKey++;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_completed) {
      return StageVictoryOverlay(
        gameName: widget.game.name,
        embersEarned: _embers,
        verse: widget.verse,
        onPlayAgain: _playAgain,
        onExitToArmory: () => context.go('/armory'),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.game.name,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            tooltip: ref.watch(appStateProvider).soundEnabled
                ? 'Mute sound'
                : 'Unmute sound',
            icon: Icon(
              ref.watch(appStateProvider).soundEnabled
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
              color: KeeperColors.lampGold,
            ),
            onPressed: () {
              final next = !ref.read(appStateProvider).soundEnabled;
              KeeperSfx.instance.setEnabled(next);
              ref.read(appStateProvider.notifier).setSoundEnabled(next);
            },
          ),
          IconButton(
            tooltip: 'How to play',
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              backgroundColor: KeeperColors.midnight,
              builder: (_) => SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.game.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: KeeperColors.lampGold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.howToPlay,
                        style: const TextStyle(height: 1.45),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: KeyedSubtree(
          key: ValueKey(_sessionKey),
          child: widget.bodyBuilder(context, _onComplete),
        ),
      ),
    );
  }
}
