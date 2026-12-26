import 'package:flutter/material.dart';
import 'armor_piece.dart';

enum GameMode { practice, dailyChallenge, weeklyChallenge, live, levels }

class GameDefinition {
  const GameDefinition({
    required this.id,
    required this.name,
    required this.tagline,
    required this.icon,
    required this.modes,
    this.armorPiece,
    this.usesFlame = false,
    this.supportsOffline = true,
  });

  final String id;
  final String name;
  final String tagline;
  final IconData icon;
  final List<GameMode> modes;
  final ArmorPieceId? armorPiece;
  final bool usesFlame;
  final bool supportsOffline;
}

const List<GameDefinition> kAllGames = [
  GameDefinition(
    id: 'gatehouse_crossword',
    name: 'Gatehouse Crossword',
    tagline: '5x5 mini crossword with clues from a passage.',
    icon: Icons.grid_on_rounded,
    modes: [GameMode.practice, GameMode.dailyChallenge],
    armorPiece: ArmorPieceId.belt,
  ),
  GameDefinition(
    id: 'watchword',
    name: 'Watchword',
    tagline: 'Read a verse and guess its reference in 6 tries.',
    icon: Icons.menu_book_rounded,
    modes: [GameMode.practice, GameMode.dailyChallenge],
    armorPiece: ArmorPieceId.belt,
  ),
  GameDefinition(
    id: 'ark_keeper',
    name: 'Ark Keeper',
    tagline: 'Guide pairs up the ramp when the path is clear.',
    icon: Icons.sailing_rounded,
    modes: [GameMode.practice, GameMode.levels],
    armorPiece: ArmorPieceId.shoes,
    usesFlame: true,
  ),
  GameDefinition(
    id: 'exodus_run',
    name: 'Exodus Run',
    tagline: 'Collect word scrolls in verse order on the run.',
    icon: Icons.directions_run_rounded,
    modes: [GameMode.practice, GameMode.dailyChallenge, GameMode.levels],
    armorPiece: ArmorPieceId.shoes,
    usesFlame: true,
  ),
  GameDefinition(
    id: 'giant_slayer',
    name: 'Giant Slayer',
    tagline: 'Aim the sling and knock down verse words in order.',
    icon: Icons.gps_fixed_rounded,
    modes: [GameMode.practice, GameMode.dailyChallenge, GameMode.levels],
    armorPiece: ArmorPieceId.shield,
    usesFlame: true,
  ),
  GameDefinition(
    id: 'armor_up_live',
    name: 'Armor Up Live',
    tagline: 'Shared timed verse rounds with your fellowship.',
    icon: Icons.bolt_rounded,
    modes: [GameMode.practice, GameMode.live],
  ),
  GameDefinition(
    id: 'hidden_treasure',
    name: 'Hidden Treasure',
    tagline: 'Themed word hunt on a free-form letter board.',
    icon: Icons.diamond_rounded,
    modes: [GameMode.practice, GameMode.weeklyChallenge],
    armorPiece: ArmorPieceId.breastplate,
  ),
  GameDefinition(
    id: 'cornerstone',
    name: 'Cornerstone',
    tagline: 'Build Bible names and places from seven letters.',
    icon: Icons.foundation_rounded,
    modes: [GameMode.practice, GameMode.weeklyChallenge],
    armorPiece: ArmorPieceId.helmet,
  ),
  GameDefinition(
    id: 'sowers_field',
    name: "Sower's Field",
    tagline: 'Recall each word before thorns overgrow the field.',
    icon: Icons.eco_rounded,
    modes: [GameMode.practice, GameMode.dailyChallenge],
    armorPiece: ArmorPieceId.sword,
  ),
  GameDefinition(
    id: 'kingdom_links',
    name: 'Kingdom Links',
    tagline: 'Uncover 5 groups of 3 linked Scripture clues.',
    icon: Icons.hub_rounded,
    modes: [GameMode.practice, GameMode.dailyChallenge],
    armorPiece: ArmorPieceId.breastplate,
  ),
  GameDefinition(
    id: 'truth_striker',
    name: 'Truth Striker',
    tagline: 'Hear the verse read aloud and strike its reference.',
    icon: Icons.shield_rounded,
    modes: [GameMode.practice, GameMode.dailyChallenge],
    armorPiece: ArmorPieceId.shield,
    usesFlame: true,
  ),
  GameDefinition(
    id: 'keyring',
    name: 'Keyring',
    tagline: 'Match verses to their references like keys to locks.',
    icon: Icons.vpn_key_rounded,
    modes: [GameMode.practice],
    armorPiece: ArmorPieceId.helmet,
  ),
  GameDefinition(
    id: 'truth_test',
    name: 'Truth Test',
    tagline: 'Spot the verse that answers the day\'s theme.',
    icon: Icons.verified_rounded,
    modes: [GameMode.practice, GameMode.dailyChallenge],
    armorPiece: ArmorPieceId.belt,
  ),
  GameDefinition(
    id: 'rebuild_the_wall',
    name: 'Rebuild the Wall',
    tagline: 'Place scrambled words stone by stone in order.',
    icon: Icons.castle_rounded,
    modes: [GameMode.practice, GameMode.dailyChallenge],
    armorPiece: ArmorPieceId.sword,
  ),
  GameDefinition(
    id: 'prayer_watch',
    name: 'Prayer Watch',
    tagline: 'Keep the lamp lit across seven guided prayer stations.',
    icon: Icons.local_fire_department_rounded,
    modes: [GameMode.practice],
  ),
];
