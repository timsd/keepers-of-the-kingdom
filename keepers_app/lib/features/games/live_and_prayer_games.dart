import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/services/keeper_sfx.dart';
import '../../../core/theme/keeper_colors.dart';
import '../../../data/models/game_definition.dart';
import '../../../data/models/verse.dart';
import '../../../data/repositories/verse_bank.dart';
import 'shared/game_hud.dart';
import 'shared/game_scaffold.dart';

/// 1. Armor Up Live (Swords Up Live) — Timed rapid-fire round matching verses to themes.
class ArmorUpLiveGame extends StatefulWidget {
  const ArmorUpLiveGame({super.key, required this.game});
  final GameDefinition game;

  @override
  State<ArmorUpLiveGame> createState() => _ArmorUpLiveGameState();
}

class _ArmorUpLiveGameState extends State<ArmorUpLiveGame> {
  final _rng = math.Random();
  static const int _totalQuestions = 10;
  int _qIndex = 0;
  int _score = 0;
  int _streak = 0;
  int _secondsLeft = 60;
  Timer? _timer;
  late Verse _target;
  late List<Verse> _choices;
  String? _pickedId;

  @override
  void initState() {
    super.initState();
    _loadQuestion();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _loadQuestion() {
    final pool = List<Verse>.from(VerseBank.all)..shuffle(_rng);
    _target = pool.first;
    _choices = [_target, ...pool.skip(1).take(3)]..shuffle(_rng);
    _pickedId = null;
  }

  void _answer(Verse chosen, void Function(int) complete) {
    if (_pickedId != null) return;
    final ok = chosen.id == _target.id;
    setState(() {
      _pickedId = chosen.id;
      if (ok) {
        KeeperSfx.instance.chime();
        _streak++;
        _score += 15 + _streak * 5;
      } else {
        KeeperSfx.instance.shatter();
        _streak = 0;
      }
    });
    Future<void>.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      if (_qIndex + 1 >= _totalQuestions || _secondsLeft <= 0) {
        _timer?.cancel();
        complete(math.max(20, _score));
      } else {
        setState(() {
          _qIndex++;
          _loadQuestion();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameSessionHost(
      game: widget.game,
      verse: _target,
      howToPlay:
          'Beat the 60-second clock across 10 rapid-fire questions! Read the verse and tap the matching Bible Reference as fast as you can.',
      bodyBuilder: (context, complete) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KeeperGameHud(
                roundLabel: 'Q ${_qIndex + 1} / $_totalQuestions',
                progress: (_qIndex + 1) / _totalQuestions,
                timerText: '${_secondsLeft}s',
                streak: _streak,
                score: _score,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: KeeperColors.nightBlue,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: KeeperColors.lampGold.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  _target.text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    height: 1.45,
                    fontWeight: FontWeight.w700,
                    color: KeeperColors.creamGold,
                  ),
                ),
              ),
              const Spacer(),
              for (final v in _choices) ...[
                Material(
                  color: _pickedId == null
                      ? KeeperColors.midnight
                      : (v.id == _target.id
                          ? const Color(0xFF16A34A).withValues(alpha: 0.25)
                          : (_pickedId == v.id
                              ? KeeperColors.thornRed.withValues(alpha: 0.25)
                              : KeeperColors.midnight)),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _answer(v, complete),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _pickedId != null && v.id == _target.id
                              ? const Color(0xFF22C55E)
                              : KeeperColors.shieldTop,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.bolt_rounded,
                            color: KeeperColors.lampGold,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            v.reference,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                              color: KeeperColors.creamGold,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            _pickedId != null && v.id == _target.id
                                ? Icons.check_circle_rounded
                                : Icons.chevron_right_rounded,
                            size: 20,
                            color: _pickedId != null && v.id == _target.id
                                ? KeeperColors.truthGreen
                                : KeeperColors.mist.withValues(alpha: 0.6),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// 2. Prayer Watch — Calm 3-step guided prayer and armor watch.
class PrayerWatchGame extends StatefulWidget {
  const PrayerWatchGame({super.key, required this.game});
  final GameDefinition game;

  @override
  State<PrayerWatchGame> createState() => _PrayerWatchGameState();
}

class _PrayerWatchGameState extends State<PrayerWatchGame> {
  static const List<({String title, String prompt, String prayer, String ref})>
      _steps = [
    (
      title: '1. Stand in Truth',
      prompt: 'Thank God for His unchanging Word and buckle on the Belt of Truth.',
      prayer: 'Lord, anchor my heart in Your truth today so no lie can shake me.',
      ref: 'Ephesians 6:14',
    ),
    (
      title: '2. Raise the Shield',
      prompt: 'Lift your Shield of Faith against fear, doubt, and discouragement.',
      prayer: 'Jesus, I trust You above what I feel. Extinguish every dart of fear.',
      ref: 'Ephesians 6:16',
    ),
    (
      title: '3. Shine Your Light',
      prompt: 'Pray for courage to walk in peace and love toward someone today.',
      prayer: 'Holy Spirit, make me a Keeper of Your Kingdom in word and deed. Amen.',
      ref: 'Ephesians 6:18',
    ),
  ];

  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final cur = _steps[_step];
    return GameSessionHost(
      game: widget.game,
      verse: VerseBank.dailyVerse(),
      howToPlay:
          'Pray through each of the 3 watch steps slowly and tap Next Watch until Amen.',
      bodyBuilder: (context, complete) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KeeperGameHud(
                roundLabel: 'Watch ${_step + 1} / ${_steps.length}',
                progress: (_step + 1) / _steps.length,
                extraBadge: cur.ref,
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: KeeperColors.nightBlue,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: KeeperColors.lampGold.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 40,
                        color: KeeperColors.lampGold,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        cur.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: KeeperColors.lampGold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        cur.prompt,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.45,
                          color: KeeperColors.creamGold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: KeeperColors.midnight,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: KeeperColors.shieldTop),
                        ),
                        child: Text(
                          '"${cur.prayer}"',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontStyle: FontStyle.italic,
                            height: 1.45,
                            color: KeeperColors.creamGold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: KeeperColors.lampGold,
                  foregroundColor: KeeperColors.ink,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () {
                  if (_step + 1 >= _steps.length) {
                    complete(30);
                  } else {
                    setState(() => _step++);
                  }
                },
                child: Text(
                  _step + 1 >= _steps.length
                      ? 'Amen — Complete Watch'
                      : 'Next Watch',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
