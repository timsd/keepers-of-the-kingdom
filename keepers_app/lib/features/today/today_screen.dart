import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/keeper_sfx.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/keeper_colors.dart';
import '../../core/widgets/keeper_studio_art.dart';
import '../../data/models/armor_piece.dart';
import '../support/keep_lamp_lit_sheet.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final forgedCount = state.forgedArmor.length;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        AnimatedKnightHeroBanner(
          rankTitle: state.rankTitle,
          forgedCount: forgedCount,
          totalArmor: kArmorPieces.length,
          embers: state.embers,
          lampStreak: state.lampStreak,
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
                    const Icon(
                      Icons.local_fire_department_rounded,
                      color: KeeperColors.ember,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Lamp Streak: ${state.lampStreak} day',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$forgedCount / ${kArmorPieces.length} Armor',
                      style: const TextStyle(
                        color: KeeperColors.lampGold,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: KeeperColors.lampGold.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: KeeperColors.lampGold.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        'Rank: ${state.rankTitle} • ${state.embers} Embers',
                        style: const TextStyle(
                          color: KeeperColors.lampGold,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${state.completedGames.length}/15 Trials',
                      style: const TextStyle(
                        color: KeeperColors.mist,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: state.rankProgress,
                    minHeight: 6,
                    backgroundColor: KeeperColors.outline.withValues(alpha: 0.4),
                    valueColor: const AlwaysStoppedAnimation(KeeperColors.lampGold),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Standing Strong in Today's Battle for Truth — Put on the armor of God through salvation in Christ, Scripture memory, and puzzles.",
                  style: TextStyle(height: 1.4),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: () => context.go('/armory'),
                      icon: const Icon(Icons.shield_rounded),
                      label: const Text('Open Armory'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await ref
                            .read(appStateProvider.notifier)
                            .incrementReplayRotation();
                        if (context.mounted) context.push('/intro-replay');
                      },
                      icon: const Icon(Icons.play_circle_outline_rounded),
                      label: const Text('Replay Entrance'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const KeepLampLitBanner(),
        const SizedBox(height: 16),
        _WatchCard(
          title: 'Dawn Watch',
          subtitle: 'Read Ephesians 6:10-18 & suit up in Armor Up Live',
          icon: Icons.wb_sunny_rounded,
          ctaLabel: 'Study',
          onTap: () {
            KeeperSfx.instance.chime();
            _openDawnWatchSheet(context);
          },
        ),
        const SizedBox(height: 12),
        _WatchCard(
          title: 'Noon Watch',
          subtitle: 'Recall Scripture under pressure in Truth Test',
          icon: Icons.wb_incandescent_rounded,
          ctaLabel: 'Play',
          onTap: () {
            KeeperSfx.instance.chime();
            context.push('/game/truth_test');
          },
        ),
        const SizedBox(height: 12),
        _WatchCard(
          title: 'Dusk Watch',
          subtitle: 'Quiet your heart in Prayer Watch',
          icon: Icons.nights_stay_rounded,
          ctaLabel: 'Pray',
          onTap: () {
            KeeperSfx.instance.chime();
            context.push('/game/prayer_watch');
          },
        ),
      ],
    );
  }

  void _openDawnWatchSheet(BuildContext context) {
    const passage =
        'Be strong in the Lord and in his mighty power. Put on the full armor of God, so that you can take your stand against the devil schemes. Stand firm then, with the belt of truth buckled around your waist, with the breastplate of righteousness in place, and with your feet fitted with the readiness that comes from the gospel of peace.';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: KeeperColors.nightBlue,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.wb_sunny_rounded, color: KeeperColors.lampGold),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Dawn Watch — Ephesians 6:10-18',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Read aloud',
                    onPressed: () => KeeperSfx.instance.speakVerse(passage),
                    icon: const Icon(Icons.volume_up_rounded,
                        color: KeeperColors.lampGold),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                passage,
                style: TextStyle(height: 1.5, color: KeeperColors.parchment),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () {
                  KeeperSfx.instance.stopSpeech();
                  Navigator.pop(ctx);
                  context.push('/game/armor_up_live');
                },
                icon: const Icon(Icons.shield_rounded),
                label: const Text('Suit Up in Armor Up Live'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WatchCard extends StatelessWidget {
  const _WatchCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.ctaLabel,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String ctaLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: KeeperColors.shieldTop,
            child: Icon(icon, color: KeeperColors.lampGold),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text(subtitle),
          trailing: FilledButton.tonal(
            onPressed: onTap,
            child: Text(ctaLabel),
          ),
        ),
      ),
    );
  }
}
