import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/keeper_sfx.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/keeper_colors.dart';
import '../../core/widgets/keeper_studio_art.dart';
import '../../data/models/armor_piece.dart';
import '../../data/models/game_definition.dart';

class ArmoryScreen extends ConsumerStatefulWidget {
  const ArmoryScreen({super.key});

  @override
  ConsumerState<ArmoryScreen> createState() => _ArmoryScreenState();
}

class _ArmoryScreenState extends ConsumerState<ArmoryScreen> {
  ArmorPieceId? _selectedArmor;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final selectedPiece = _selectedArmor == null
        ? null
        : kArmorPieces.where((p) => p.id == _selectedArmor).firstOrNull;
    final games = _selectedArmor == null
        ? kAllGames
        : kAllGames
            .where((g) =>
                g.armorPiece == _selectedArmor ||
                (selectedPiece?.gameIds.contains(g.id) ?? false))
            .toList(growable: false);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        AnimatedKnightHeroBanner(
          rankTitle: state.rankTitle,
          forgedCount: state.forgedArmor.length,
          totalArmor: kArmorPieces.length,
          embers: state.embers,
          lampStreak: state.lampStreak,
          compact: true,
        ),
        const SizedBox(height: 16),
        const Text(
          'Armor of God — Select a Piece to Study & Forge',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              selected: _selectedArmor == null,
              label: Text('All (${kAllGames.length})'),
              selectedColor: KeeperColors.lampGold.withValues(alpha: 0.28),
              onSelected: (_) {
                KeeperSfx.instance.tick();
                setState(() => _selectedArmor = null);
              },
            ),
            ...kArmorPieces.map((piece) {
              final forged = state.forgedArmor.contains(piece.id);
              final selected = _selectedArmor == piece.id;
              return ChoiceChip(
                selected: selected,
                avatar: Icon(
                  forged ? Icons.verified_rounded : Icons.shield_outlined,
                  size: 16,
                  color: forged ? KeeperColors.truthGreen : KeeperColors.lampGold,
                ),
                label: Text('${piece.shortName} (${piece.reference})'),
                selectedColor: KeeperColors.lampGold.withValues(alpha: 0.28),
                onSelected: (_) {
                  KeeperSfx.instance.tick();
                  setState(() => _selectedArmor = selected ? null : piece.id);
                },
              );
            }),
          ],
        ),
        if (selectedPiece != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: KeeperColors.nightBlue,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: KeeperColors.lampGold.withValues(alpha: 0.45),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      state.forgedArmor.contains(selectedPiece.id)
                          ? Icons.verified_rounded
                          : Icons.auto_awesome_rounded,
                      color: state.forgedArmor.contains(selectedPiece.id)
                          ? KeeperColors.truthGreen
                          : KeeperColors.lampGold,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${selectedPiece.name} (${selectedPiece.reference})',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Read aloud',
                      onPressed: () => KeeperSfx.instance.speakVerse(
                        '${selectedPiece.name}, ${selectedPiece.reference}. ${selectedPiece.summary}',
                      ),
                      icon: const Icon(Icons.volume_up_rounded,
                          color: KeeperColors.lampGold),
                    ),
                  ],
                ),
                Text(
                  selectedPiece.summary,
                  style: const TextStyle(height: 1.4, color: KeeperColors.mist),
                ),
                const SizedBox(height: 6),
                Text(
                  state.forgedArmor.contains(selectedPiece.id)
                      ? 'Forged in your Armory! Replay any trial below to raise your score.'
                      : 'Complete any trial below to forge the ${selectedPiece.name}.',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: state.forgedArmor.contains(selectedPiece.id)
                        ? KeeperColors.truthGreen
                        : KeeperColors.lampGold,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 22),
        Text(
          selectedPiece == null
              ? 'Fifteen Trials (${games.length} Games)'
              : '${selectedPiece.shortName} Trials (${games.length})',
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        const SizedBox(height: 10),
        ...games.map((game) {
          final done = state.completedGames.contains(game.id);
          final best = state.gameBestScores[game.id];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              onTap: () {
                KeeperSfx.instance.chime();
                context.push('/game/${game.id}');
              },
              trailing: Icon(
                done ? Icons.check_circle_rounded : Icons.play_arrow_rounded,
                color: done ? KeeperColors.truthGreen : KeeperColors.lampGold,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Container(
                width: 46,
                height: 54,
                decoration: BoxDecoration(
                  color: KeeperColors.shieldTop,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                    bottomLeft: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
                  border: Border.all(
                    color: KeeperColors.lampGold.withValues(alpha: 0.45),
                  ),
                ),
                child: Icon(game.icon, color: KeeperColors.lampGold),
              ),
              title: Text(
                game.name,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(game.tagline),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (best != null) _Badge(label: 'Best: $best'),
                      if (game.usesFlame) const _Badge(label: 'Arcade'),
                      for (final m in game.modes) _Badge(label: m.name),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: KeeperColors.lampGold.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: KeeperColors.lampGold.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}
