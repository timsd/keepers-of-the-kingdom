import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/local/app_database.dart';
import '../../data/models/armor_piece.dart';
import '../../data/models/lie_truth_pair.dart';

class KeepersAppState {
  const KeepersAppState({
    required this.initialized,
    required this.introSeenVersion,
    required this.reduceFlashing,
    required this.soundEnabled,
    required this.kidsVolumeLimit,
    required this.darkTheme,
    required this.embers,
    required this.lampStreak,
    required this.forgedArmor,
    required this.lieTruthBank,
    required this.replayLaunchCount,
    this.completedGames = const {},
    this.gameBestScores = const {},
    this.sprintJoined = false,
  });

  factory KeepersAppState.initial() => const KeepersAppState(
        initialized: false,
        introSeenVersion: 0,
        reduceFlashing: false,
        soundEnabled: true,
        kidsVolumeLimit: true,
        darkTheme: true,
        embers: 25,
        lampStreak: 1,
        forgedArmor: {},
        lieTruthBank: kDefaultLieTruthTrio,
        replayLaunchCount: 0,
        completedGames: {},
        gameBestScores: {},
        sprintJoined: false,
      );

  final bool initialized;
  final int introSeenVersion;
  final bool reduceFlashing;
  final bool soundEnabled;
  final bool kidsVolumeLimit;
  final bool darkTheme;
  final int embers;
  final int lampStreak;
  final Set<ArmorPieceId> forgedArmor;
  final List<LieTruthPair> lieTruthBank;
  final int replayLaunchCount;
  final Set<String> completedGames;
  final Map<String, int> gameBestScores;
  final bool sprintJoined;

  String get rankTitle {
    if (embers >= 500 || (forgedArmor.length == 6 && completedGames.length >= 10)) {
      return 'Kingdom Champion';
    }
    if (embers >= 300 || forgedArmor.length >= 5) return 'Guardian';
    if (embers >= 150 || forgedArmor.length >= 3) return 'Watchman';
    if (embers >= 60 || forgedArmor.isNotEmpty) return 'Keeper';
    return 'Seeker';
  }

  String get nextRankTitle {
    switch (rankTitle) {
      case 'Seeker':
        return 'Keeper (60 Embers)';
      case 'Keeper':
        return 'Watchman (150 Embers)';
      case 'Watchman':
        return 'Guardian (300 Embers)';
      case 'Guardian':
        return 'Kingdom Champion (500 Embers)';
      default:
        return 'Max Rank Reached';
    }
  }

  double get rankProgress {
    if (embers >= 500) return 1.0;
    if (embers >= 300) return (embers - 300) / 200.0;
    if (embers >= 150) return (embers - 150) / 150.0;
    if (embers >= 60) return (embers - 60) / 90.0;
    return (embers / 60.0).clamp(0.0, 1.0);
  }

  bool get isFirstLaunch => introSeenVersion < 1;

  /// Picks 3 Lie/Truth pairs for Scene 3; rotates cleanly across the bank on replay.
  List<LieTruthPair> get activeLieTruthTrio {
    if (lieTruthBank.length <= 3) return lieTruthBank;
    final start = (replayLaunchCount * 3) % lieTruthBank.length;
    return List.generate(
      3,
      (i) => lieTruthBank[(start + i) % lieTruthBank.length],
    );
  }

  KeepersAppState copyWith({
    bool? initialized,
    int? introSeenVersion,
    bool? reduceFlashing,
    bool? soundEnabled,
    bool? kidsVolumeLimit,
    bool? darkTheme,
    int? embers,
    int? lampStreak,
    Set<ArmorPieceId>? forgedArmor,
    List<LieTruthPair>? lieTruthBank,
    int? replayLaunchCount,
    Set<String>? completedGames,
    Map<String, int>? gameBestScores,
    bool? sprintJoined,
  }) {
    return KeepersAppState(
      initialized: initialized ?? this.initialized,
      introSeenVersion: introSeenVersion ?? this.introSeenVersion,
      reduceFlashing: reduceFlashing ?? this.reduceFlashing,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      kidsVolumeLimit: kidsVolumeLimit ?? this.kidsVolumeLimit,
      darkTheme: darkTheme ?? this.darkTheme,
      embers: embers ?? this.embers,
      lampStreak: lampStreak ?? this.lampStreak,
      forgedArmor: forgedArmor ?? this.forgedArmor,
      lieTruthBank: lieTruthBank ?? this.lieTruthBank,
      replayLaunchCount: replayLaunchCount ?? this.replayLaunchCount,
      completedGames: completedGames ?? this.completedGames,
      gameBestScores: gameBestScores ?? this.gameBestScores,
      sprintJoined: sprintJoined ?? this.sprintJoined,
    );
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final appStateProvider =
    NotifierProvider<KeepersAppNotifier, KeepersAppState>(
  KeepersAppNotifier.new,
);

class KeepersAppNotifier extends Notifier<KeepersAppState> {
  static const _kIntroSeenVersion = 'introSeenVersion';
  static const _kReduceFlashing = 'reduceFlashing';
  static const _kSoundEnabled = 'soundEnabled';
  static const _kKidsVolumeLimit = 'kidsVolumeLimit';
  static const _kDarkTheme = 'darkTheme';
  static const _kEmbers = 'embers';
  static const _kLampStreak = 'lampStreak';
  static const _kReplayCount = 'replayLaunchCount';
  static const _kCompletedGames = 'completedGames';
  static const _kGameBestScores = 'gameBestScores';
  static const _kSprintJoined = 'sprintJoined';

  SharedPreferences? _prefs;

  @override
  KeepersAppState build() => KeepersAppState.initial();

  Future<void> initialize() async {
    if (state.initialized) return;
    _prefs = await SharedPreferences.getInstance();

    final db = ref.read(appDatabaseProvider);
    Set<ArmorPieceId> forged = {};
    try {
      final rawIds = await db.loadForgedArmorIds();
      forged = rawIds
          .map((name) => ArmorPieceId.values
              .where((e) => e.name == name)
              .firstOrNull)
          .whereType<ArmorPieceId>()
          .toSet();
    } catch (_) {
      // Fallback safely if SQLite is unavailable in a widget test environment.
    }

    List<LieTruthPair> bank = kDefaultLieTruthTrio;
    try {
      final rawJson =
          await rootBundle.loadString('assets/data/lie_truth_bank.json');
      final decoded = (jsonDecode(rawJson) as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(LieTruthPair.fromJson)
          .toList(growable: false);
      if (decoded.length >= 3) {
        bank = decoded;
      }
    } catch (_) {}

    Set<String> completed = {};
    Map<String, int> bestScores = {};
    try {
      completed = (_prefs?.getStringList(_kCompletedGames) ?? const []).toSet();
      final rawScores = _prefs?.getString(_kGameBestScores);
      if (rawScores != null && rawScores.isNotEmpty) {
        final decoded = jsonDecode(rawScores) as Map<String, dynamic>;
        bestScores = decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
      }
    } catch (_) {}

    state = state.copyWith(
      initialized: true,
      introSeenVersion: _prefs?.getInt(_kIntroSeenVersion) ?? 0,
      reduceFlashing: _prefs?.getBool(_kReduceFlashing) ?? false,
      soundEnabled: _prefs?.getBool(_kSoundEnabled) ?? true,
      kidsVolumeLimit: _prefs?.getBool(_kKidsVolumeLimit) ?? true,
      darkTheme: _prefs?.getBool(_kDarkTheme) ?? true,
      embers: _prefs?.getInt(_kEmbers) ?? 25,
      lampStreak: _prefs?.getInt(_kLampStreak) ?? 1,
      replayLaunchCount: _prefs?.getInt(_kReplayCount) ?? 0,
      forgedArmor: forged,
      lieTruthBank: bank,
      completedGames: completed,
      gameBestScores: bestScores,
      sprintJoined: _prefs?.getBool(_kSprintJoined) ?? false,
    );
  }

  Future<void> markIntroSeen() async {
    await _prefs?.setInt(_kIntroSeenVersion, 1);
    final nextReplay = state.replayLaunchCount + 1;
    await _prefs?.setInt(_kReplayCount, nextReplay);
    state = state.copyWith(
      introSeenVersion: 1,
      replayLaunchCount: nextReplay,
    );
  }

  Future<void> incrementReplayRotation() async {
    final nextReplay = state.replayLaunchCount + 1;
    await _prefs?.setInt(_kReplayCount, nextReplay);
    state = state.copyWith(replayLaunchCount: nextReplay);
  }

  Future<void> setReduceFlashing(bool value) async {
    await _prefs?.setBool(_kReduceFlashing, value);
    state = state.copyWith(reduceFlashing: value);
  }

  Future<void> setSoundEnabled(bool value) async {
    await _prefs?.setBool(_kSoundEnabled, value);
    state = state.copyWith(soundEnabled: value);
  }

  Future<void> setKidsVolumeLimit(bool value) async {
    await _prefs?.setBool(_kKidsVolumeLimit, value);
    state = state.copyWith(kidsVolumeLimit: value);
  }

  Future<void> setDarkTheme(bool value) async {
    await _prefs?.setBool(_kDarkTheme, value);
    state = state.copyWith(darkTheme: value);
  }

  Future<void> toggleArmorForged(ArmorPieceId id) async {
    final next = Set<ArmorPieceId>.from(state.forgedArmor);
    final nowForged = !next.contains(id);
    if (nowForged) {
      next.add(id);
    } else {
      next.remove(id);
    }
    state = state.copyWith(
      forgedArmor: next,
      embers: math.max(0, state.embers + (nowForged ? 15 : -15)),
    );
    await _prefs?.setInt(_kEmbers, state.embers);
    try {
      await ref.read(appDatabaseProvider).setArmorForged(id.name, nowForged);
    } catch (_) {}
  }

  Future<void> setSprintJoined(bool joined) async {
    await _prefs?.setBool(_kSprintJoined, joined);
    state = state.copyWith(sprintJoined: joined);
  }

  Future<void> recordStageCompletion({
    required int embersEarned,
    ArmorPieceId? armorPiece,
    String? gameId,
    int? score,
  }) async {
    final nextArmor = Set<ArmorPieceId>.from(state.forgedArmor);
    if (armorPiece != null) {
      nextArmor.add(armorPiece);
    }
    final nextCompleted = Set<String>.from(state.completedGames);
    final nextScores = Map<String, int>.from(state.gameBestScores);
    if (gameId != null) {
      nextCompleted.add(gameId);
      final effectiveScore = score ?? (embersEarned * 10);
      final prev = nextScores[gameId] ?? 0;
      if (effectiveScore > prev) {
        nextScores[gameId] = effectiveScore;
      }
    }
    final nextEmbers = state.embers + embersEarned;
    state = state.copyWith(
      embers: nextEmbers,
      forgedArmor: nextArmor,
      completedGames: nextCompleted,
      gameBestScores: nextScores,
    );
    await _prefs?.setInt(_kEmbers, nextEmbers);
    await _prefs?.setStringList(_kCompletedGames, nextCompleted.toList());
    await _prefs?.setString(_kGameBestScores, jsonEncode(nextScores));
    if (armorPiece != null) {
      try {
        await ref
            .read(appDatabaseProvider)
            .setArmorForged(armorPiece.name, true);
      } catch (_) {}
    }
  }
}
