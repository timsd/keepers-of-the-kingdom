import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/keeper_sfx.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/keeper_colors.dart';

class FellowshipScreen extends ConsumerWidget {
  const FellowshipScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final entries = <_LeaderEntry>[
      _LeaderEntry(
        name: 'You (${state.rankTitle})',
        embers: state.embers,
        trials: state.completedGames.length,
        armor: state.forgedArmor.length,
        isYou: true,
      ),
      const _LeaderEntry(name: 'Daniel', embers: 320, trials: 12, armor: 5),
      const _LeaderEntry(name: 'Esther', embers: 245, trials: 10, armor: 4),
      const _LeaderEntry(name: 'Timothy', embers: 160, trials: 7, armor: 3),
      const _LeaderEntry(name: 'Lydia', embers: 95, trials: 4, armor: 2),
    ]..sort((a, b) => b.embers.compareTo(a.embers));

    final yourRank = entries.indexWhere((e) => e.isYou) + 1;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: KeeperColors.lampGold.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        state.sprintJoined ? 'ACTIVE SPRINT' : 'FELLOWSHIP SPRINT',
                        style: const TextStyle(
                          color: KeeperColors.lampGold,
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Rank #$yourRank',
                      style: const TextStyle(
                        color: KeeperColors.truthGreen,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  '7-Day Armor of God Sprint',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Ephesians 6:10-18 • Family & Class Gathering',
                  style: TextStyle(color: KeeperColors.mist),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      KeeperSfx.instance.chime();
                      if (!state.sprintJoined) {
                        ref.read(appStateProvider.notifier).setSprintJoined(true);
                      } else {
                        context.push('/game/truth_striker');
                      }
                    },
                    icon: Icon(state.sprintJoined
                        ? Icons.play_arrow_rounded
                        : Icons.emoji_events_rounded),
                    label: Text(state.sprintJoined
                        ? 'Play Sprint Trial (Truth Striker)'
                        : 'Join Fellowship Challenge'),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: KeeperColors.midnight.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How this works',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: KeeperColors.lampGold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Every trial you complete in the Armory adds Embers and forged Armor automatically to your Kingdom Rank.',
                        style: TextStyle(height: 1.4, color: KeeperColors.mist),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _StatBox(label: 'Keepers', value: '${entries.length}'),
                    const SizedBox(width: 8),
                    _StatBox(label: 'Embers', value: '${state.embers}'),
                    const SizedBox(width: 8),
                    _StatBox(
                        label: 'Trials',
                        value: '${state.completedGames.length}/15'),
                    const SizedBox(width: 8),
                    _StatBox(label: 'Armor', value: '${state.forgedArmor.length}/6'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Kingdom Leaderboard',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: [
              for (int i = 0; i < entries.length; i++)
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: entries[i].isYou
                        ? KeeperColors.lampGold.withValues(alpha: 0.25)
                        : KeeperColors.shieldTop,
                    child: Text(
                      '#${i + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: entries[i].isYou
                            ? KeeperColors.lampGold
                            : KeeperColors.parchment,
                      ),
                    ),
                  ),
                  title: Text(
                    entries[i].name,
                    style: TextStyle(
                      fontWeight:
                          entries[i].isYou ? FontWeight.w900 : FontWeight.w700,
                      color: entries[i].isYou
                          ? KeeperColors.lampGold
                          : KeeperColors.parchment,
                    ),
                  ),
                  subtitle: Text(
                    '${entries[i].armor}/6 Armor • ${entries[i].trials} Trials',
                  ),
                  trailing: Text(
                    '${entries[i].embers} Embers',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: KeeperColors.truthGreen,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: KeeperColors.midnight.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 15,
                color: KeeperColors.truthGreen,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: KeeperColors.mist),
            ),
          ],
        ),
      ),
    );
  }
}

class _LeaderEntry {
  const _LeaderEntry({
    required this.name,
    required this.embers,
    required this.trials,
    required this.armor,
    this.isYou = false,
  });

  final String name;
  final int embers;
  final int trials;
  final int armor;
  final bool isYou;
}
