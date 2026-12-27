import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/keeper_sfx.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/keeper_colors.dart';
import '../../core/widgets/keeper_studio_art.dart';
import '../../data/models/armor_piece.dart';

class JourneyScreen extends ConsumerWidget {
  const JourneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final forgedCount = state.forgedArmor.length;
    final nextUnforged = kArmorPieces
        .where((p) => !state.forgedArmor.contains(p.id))
        .firstOrNull;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        AnimatedKnightHeroBanner(
          rankTitle: state.rankTitle,
          forgedCount: forgedCount,
          totalArmor: kArmorPieces.length,
          embers: state.embers,
          lampStreak: state.lampStreak,
          compact: true,
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.military_tech_rounded,
                        color: KeeperColors.lampGold),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Kingdom Course: ${state.rankTitle}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          color: KeeperColors.lampGold,
                        ),
                      ),
                    ),
                    Text(
                      '$forgedCount / ${kArmorPieces.length} forged',
                      style: const TextStyle(
                        color: KeeperColors.mist,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Next rank: ${state.nextRankTitle} • ${state.embers} Embers',
                  style: const TextStyle(color: KeeperColors.mist, fontSize: 13),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: forgedCount / kArmorPieces.length,
                    minHeight: 7,
                    backgroundColor: KeeperColors.outline.withValues(alpha: 0.4),
                    valueColor:
                        const AlwaysStoppedAnimation(KeeperColors.truthGreen),
                  ),
                ),
                const SizedBox(height: 14),
                ...kArmorPieces.map((p) {
                  final forged = state.forgedArmor.contains(p.id);
                  final doneTrials = p.gameIds
                      .where(state.completedGames.contains)
                      .length;
                  final targetGameId = p.gameIds
                          .where((id) => !state.completedGames.contains(id))
                          .firstOrNull ??
                      p.gameIds.first;
                  return ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    leading: Icon(
                      forged
                          ? Icons.verified_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color:
                          forged ? KeeperColors.truthGreen : KeeperColors.lampGold,
                    ),
                    title: Text(
                      '${p.name} (${p.reference})',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      '${p.summary} • $doneTrials/${p.gameIds.length} trials',
                    ),
                    trailing: FilledButton.tonal(
                      onPressed: () {
                        KeeperSfx.instance.chime();
                        context.push('/game/$targetGameId');
                      },
                      child: Text(forged ? 'Replay' : 'Practice'),
                    ),
                  );
                }),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      KeeperSfx.instance.chime();
                      final target = nextUnforged?.gameIds.first ??
                          kArmorPieces.first.gameIds.first;
                      context.push('/game/$target');
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      nextUnforged == null
                          ? 'Train Any Trial'
                          : 'Begin Training: ${nextUnforged.shortName}',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Truth vs. Lies — Battle Card',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
                const SizedBox(height: 10),
                ...state.activeLieTruthTrio.map(
                  (pair) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: KeeperColors.midnight.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: KeeperColors.outline.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Lie: "${pair.lie}"',
                                style: const TextStyle(
                                  color: KeeperColors.thornRed,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Truth: ${pair.truth} (${pair.reference})',
                                style: const TextStyle(
                                  color: KeeperColors.truthGreen,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Speak truth',
                          onPressed: () => KeeperSfx.instance.speakVerse(
                            '${pair.truth}. ${pair.reference}',
                          ),
                          icon: const Icon(Icons.volume_up_rounded,
                              color: KeeperColors.lampGold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
