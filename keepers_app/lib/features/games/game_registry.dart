import 'package:flutter/material.dart';
import '../../data/models/game_definition.dart';
import 'flame_arcade_games.dart';
import 'live_and_prayer_games.dart';
import 'puzzle_board_games.dart';
import 'word_verse_games.dart';

Widget buildGameScreen(String gameId) {
  final game = kAllGames.firstWhere(
    (g) => g.id == gameId,
    orElse: () => kAllGames.first,
  );
  return switch (game.id) {
    'gatehouse_crossword' => GatehouseCrosswordGame(game: game),
    'watchword' => WatchwordGame(game: game),
    'ark_keeper' => ArkKeeperGameScreen(game: game),
    'exodus_run' => ExodusRunGameScreen(game: game),
    'giant_slayer' => GiantSlayerGameScreen(game: game),
    'armor_up_live' => ArmorUpLiveGame(game: game),
    'hidden_treasure' => HiddenTreasureGame(game: game),
    'cornerstone' => CornerstoneGame(game: game),
    'sowers_field' => SowersFieldGame(game: game),
    'kingdom_links' => KingdomLinksGame(game: game),
    'truth_striker' => TruthStrikerGameScreen(game: game),
    'keyring' => KeyringGame(game: game),
    'truth_test' => TruthTestGame(game: game),
    'rebuild_the_wall' => RebuildWallGame(game: game),
    'prayer_watch' => PrayerWatchGame(game: game),
    _ => TruthTestGame(game: game),
  };
}
