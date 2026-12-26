import 'dart:async';
import 'dart:math' as math;
import 'package:flame/game.dart' hide Matrix4;
import 'package:flutter/material.dart';
import '../../../core/services/keeper_sfx.dart';
import '../../../core/theme/keeper_colors.dart';
import '../../../core/widgets/keeper_studio_art.dart';
import '../../../data/models/game_definition.dart';
import '../../../data/models/verse.dart';
import '../../../data/repositories/verse_bank.dart';
import 'shared/game_hud.dart';
import 'shared/game_scaffold.dart';

/// 1. Truth Striker (Scripture Striker) — Blast the asteroid carrying the matching reference.
class TruthStrikerGameScreen extends StatefulWidget {
  const TruthStrikerGameScreen({super.key, required this.game});
  final GameDefinition game;

  @override
  State<TruthStrikerGameScreen> createState() => _TruthStrikerGameScreenState();
}

class _TruthStrikerGameScreenState extends State<TruthStrikerGameScreen>
    with SingleTickerProviderStateMixin {
  final _rng = math.Random();
  static const int _totalQuestions = 10;
  int _questionIdx = 0;
  int _score = 0;
  int _streak = 0;
  int _secondsLeft = 75;
  int _countdown = 5;
  bool _ready = false;
  Timer? _timer;
  Timer? _readyTimer;
  late Verse _target;
  late List<Verse> _choices;
  String? _feedback;
  Offset? _laserTarget;
  late final AnimationController _laserCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );

  static const List<Alignment> _asteroidSlots = [
    Alignment(-0.68, -0.78),
    Alignment(0.68, -0.58),
    Alignment(-0.52, 0.08),
    Alignment(0.62, 0.14),
  ];

  @override
  void initState() {
    super.initState();
    _loadQuestion(speak: false);
    _readyTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_countdown <= 1) {
        t.cancel();
        _beginPlay();
      } else {
        setState(() => _countdown--);
      }
    });
  }

  void _beginPlay() {
    if (_ready) return;
    _readyTimer?.cancel();
    setState(() => _ready = true);
    KeeperSfx.instance.speakVerse(_target.text);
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
    _readyTimer?.cancel();
    _laserCtrl.dispose();
    KeeperSfx.instance.stopSpeech();
    super.dispose();
  }

  void _loadQuestion({bool speak = true}) {
    final pool = List<Verse>.from(VerseBank.all)..shuffle(_rng);
    _target = pool.first;
    _choices = [_target, ...pool.skip(1).take(3)]..shuffle(_rng);
    _feedback = null;
    _laserTarget = null;
    if (speak) {
      KeeperSfx.instance.speakVerse(_target.text);
    }
  }

  void _blast(Verse chosen, Alignment slot, void Function(int) complete) {
    if (!_ready || _feedback != null) return;
    KeeperSfx.instance.whooshUp();
    final hit = chosen.id == _target.id;
    setState(() {
      _laserTarget = Offset((slot.x + 1) / 2, (slot.y + 1) / 2);
      _laserCtrl.forward(from: 0);
      if (hit) {
        KeeperSfx.instance.chime();
        _streak++;
        _score += 12 + _streak * 4;
        _feedback = 'Direct hit! ${_target.reference}';
      } else {
        KeeperSfx.instance.shatter();
        _streak = 0;
        _feedback = 'Missed! Target was ${_target.reference}';
      }
    });
    Future<void>.delayed(const Duration(milliseconds: 620), () {
      if (!mounted) return;
      if (_questionIdx + 1 >= _totalQuestions || _secondsLeft <= 0) {
        _timer?.cancel();
        KeeperSfx.instance.stopSpeech();
        complete(math.max(20, _score));
      } else {
        setState(() {
          _questionIdx++;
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
          'Listen to the verse read aloud and shoot the asteroid stone carrying its matching Bible reference! 10 rounds.',
      bodyBuilder: (context, complete) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Column(
            children: [
              KeeperGameHud(
                roundLabel: 'Q ${_questionIdx + 1} / $_totalQuestions',
                progress: (_questionIdx + 1) / _totalQuestions,
                timerText: '${_secondsLeft}s',
                streak: _streak,
                score: _score,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: AnimatedBuilder(
                  animation: _laserCtrl,
                  builder: (_, child) => StudioBattleArenaBackdrop(
                    flashColor: _feedback == null
                        ? null
                        : (_feedback!.startsWith('Direct hit')
                            ? KeeperColors.truthGreen
                            : KeeperColors.ember),
                    flashProgress: _laserCtrl.value,
                    child: child!,
                  ),
                  child: Stack(
                    children: [
                      Opacity(
                        opacity: 0.48,
                        child: GameWidget(
                          key: ValueKey('striker_$_questionIdx'),
                          game: _StarfieldBackdropFlame(),
                        ),
                      ),
                    if (_laserTarget != null)
                      AnimatedBuilder(
                        animation: _laserCtrl,
                        builder: (_, _) => CustomPaint(
                          size: Size.infinite,
                          painter: _LaserBoltPainter(
                            targetFraction: _laserTarget!,
                            progress: _laserCtrl.value,
                            isHit: _feedback?.startsWith('Direct') ?? true,
                          ),
                        ),
                      ),
                    if (!_ready)
                      Center(
                        child: GestureDetector(
                          onTap: _beginPlay,
                          child: Container(
                            margin: const EdgeInsets.all(24),
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: KeeperColors.nightBlue.withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: KeeperColors.lampGold.withValues(alpha: 0.65),
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _target.text,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    height: 1.4,
                                    fontWeight: FontWeight.w800,
                                    color: KeeperColors.creamGold,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  '$_countdown',
                                  style: const TextStyle(
                                    fontSize: 42,
                                    fontWeight: FontWeight.w900,
                                    color: KeeperColors.lampGold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Tap to start',
                                  style: TextStyle(color: KeeperColors.mist),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  for (var i = 0; i < _choices.length; i++)
                                    Align(
                                      alignment: _asteroidSlots[i % _asteroidSlots.length],
                                      child: _AsteroidStone(
                                        reference: _choices[i].reference,
                                        highlight: _feedback == null
                                            ? null
                                            : (_choices[i].id == _target.id),
                                        onTap: () => _blast(
                                          _choices[i],
                                          _asteroidSlots[i % _asteroidSlots.length],
                                          complete,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (_feedback != null) ...[
                              Text(
                                _feedback!,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: KeeperColors.lampGold,
                                ),
                              ),
                              const SizedBox(height: 6),
                            ],
                            IconButton(
                              tooltip: 'Replay verse aloud',
                              onPressed: () =>
                                  KeeperSfx.instance.speakVerse(_target.text),
                              style: IconButton.styleFrom(
                                backgroundColor: KeeperColors.nightBlue,
                              ),
                              icon: const Icon(
                                Icons.replay_rounded,
                                color: KeeperColors.lampGold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: KeeperColors.midnight.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: KeeperColors.lampGold.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Text(
                                _target.text,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  height: 1.35,
                                  fontWeight: FontWeight.w700,
                                  color: KeeperColors.creamGold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Icon(
                              Icons.rocket_launch_rounded,
                              color: KeeperColors.lampGold,
                              size: 32,
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _AsteroidStone extends StatelessWidget {
  const _AsteroidStone({
    required this.reference,
    required this.onTap,
    this.highlight,
  });

  final String reference;
  final VoidCallback onTap;
  final bool? highlight;

  @override
  Widget build(BuildContext context) {
    final borderColor = highlight == null
        ? const Color(0xFF94A3B8)
        : (highlight! ? KeeperColors.truthGreen : KeeperColors.thornRed);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 112,
        height: 92,
        padding: const EdgeInsets.all(10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const RadialGradient(
            center: Alignment(-0.25, -0.3),
            colors: [Color(0xFF64748B), Color(0xFF334155), Color(0xFF1E293B)],
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(46),
            topRight: Radius.circular(38),
            bottomLeft: Radius.circular(34),
            bottomRight: Radius.circular(48),
          ),
          border: Border.all(color: borderColor, width: 2.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          reference,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 13,
            color: Colors.white,
            shadows: [Shadow(color: Colors.black, blurRadius: 4)],
          ),
        ),
      ),
    );
  }
}

class _LaserBoltPainter extends CustomPainter {
  const _LaserBoltPainter({
    required this.targetFraction,
    required this.progress,
    required this.isHit,
  });

  final Offset targetFraction;
  final double progress;
  final bool isHit;

  @override
  void paint(Canvas canvas, Size size) {
    final start = Offset(size.width * 0.5, size.height - 28);
    final end = Offset(
      size.width * targetFraction.dx.clamp(0.12, 0.88),
      size.height * (targetFraction.dy * 0.58 + 0.14),
    );
    final head = Offset.lerp(start, end, progress)!;
    final paint = Paint()
      ..color = isHit ? KeeperColors.lampGold : KeeperColors.thornRed
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(start, head, paint);
    canvas.drawCircle(
      head,
      7 * (1.2 - progress * 0.4),
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _LaserBoltPainter old) =>
      old.progress != progress || old.targetFraction != targetFraction;
}

class _StarfieldBackdropFlame extends FlameGame {
  final _rng = math.Random();
  final List<(double, double, double)> _stars = [];

  @override
  Future<void> onLoad() async {
    for (var i = 0; i < 45; i++) {
      _stars.add((_rng.nextDouble(), _rng.nextDouble(), 1.0 + _rng.nextDouble() * 2.0));
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()..color = const Color(0xFF0A1120),
    );
    final starPaint = Paint()..color = KeeperColors.creamGold.withValues(alpha: 0.45);
    for (final s in _stars) {
      canvas.drawCircle(Offset(s.$1 * size.x, s.$2 * size.y), s.$3, starPaint);
    }
  }
}

/// 2. Exodus Run (Verse Dash) — Cross the sea by tapping the next word of the verse in order.
class ExodusRunGameScreen extends StatefulWidget {
  const ExodusRunGameScreen({super.key, required this.game});
  final GameDefinition game;

  @override
  State<ExodusRunGameScreen> createState() => _ExodusRunGameScreenState();
}

class _ExodusRunGameScreenState extends State<ExodusRunGameScreen> {
  final _rng = math.Random();
  static const int _totalRounds = 10;
  int _round = 0;
  late Verse _verse;
  late List<String> _words;
  int _cursor = 0;
  int _score = 0;
  int _mistakes = 0;
  late List<String> _options;

  @override
  void initState() {
    super.initState();
    _loadRound();
  }

  void _loadRound() {
    final pool = VerseBank.all
        .where((v) => v.text.split(' ').length <= 12)
        .toList()
      ..shuffle(_rng);
    _verse = pool.first;
    _words = _verse.text.split(' ');
    _cursor = 0;
    _loadStep();
  }

  void _loadStep() {
    final target = _words[_cursor];
    final decoys = _words
        .where((w) => w != target)
        .toSet()
        .toList()
      ..shuffle(_rng);
    _options = [target, ...decoys.take(3)]..shuffle(_rng);
  }

  void _step(String chosen, void Function(int) complete) {
    if (chosen == _words[_cursor]) {
      KeeperSfx.instance.whooshUp();
      setState(() {
        _cursor++;
        _score += 10;
      });
      if (_cursor >= _words.length) {
        KeeperSfx.instance.chime();
        Future<void>.delayed(const Duration(milliseconds: 450), () {
          if (!mounted) return;
          if (_round + 1 >= _totalRounds) {
            complete(math.max(30, _score));
          } else {
            setState(() {
              _round++;
              _loadRound();
            });
          }
        });
      } else {
        setState(_loadStep);
      }
    } else {
      KeeperSfx.instance.shatter();
      setState(() {
        _mistakes++;
        _score = math.max(0, _score - 4);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _cursor / _words.length;
    return GameSessionHost(
      game: widget.game,
      verse: _verse,
      howToPlay:
          'Dash across the 3D parted sea! Tap the next word in the verse to leap forward across 10 runs.',
      bodyBuilder: (context, complete) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KeeperGameHud(
                roundLabel: 'Run ${_round + 1}/$_totalRounds • $_cursor/${_words.length}',
                progress: progress,
                extraBadge: _verse.reference,
                score: _score,
              ),
              const SizedBox(height: 12),
              Container(
                height: 168,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF0F2942), Color(0xFF1D4ED8), Color(0xFF0369A1)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: KeeperColors.lampGold.withValues(alpha: 0.45)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Transform(
                        alignment: Alignment.bottomCenter,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.0022)
                          ..rotateX(-0.55),
                        child: Container(
                          width: 170,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFFFDE68A), Color(0xFFD97706)],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: KeeperColors.midnight.withValues(alpha: 0.78),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'SHORE OF PROMISE',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                              color: KeeperColors.truthGreen,
                            ),
                          ),
                        ),
                      ),
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                        bottom: 16 + progress * 92,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: KeeperColors.midnight,
                            shape: BoxShape.circle,
                            border: Border.all(color: KeeperColors.lampGold, width: 2),
                          ),
                          child: const Icon(
                            Icons.directions_run_rounded,
                            color: KeeperColors.lampGold,
                            size: 26,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: KeeperColors.midnight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: KeeperColors.shieldTop),
                ),
                child: Text(
                  _cursor == 0
                      ? 'Tap the opening word to begin the dash...'
                      : _words.take(_cursor).join(' '),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.4,
                    fontWeight: FontWeight.w700,
                    color: KeeperColors.creamGold,
                  ),
                ),
              ),
              const Spacer(),
              const Text(
                'NEXT STEPPING STONE',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.3,
                  fontWeight: FontWeight.w800,
                  color: KeeperColors.mist,
                ),
              ),
              const SizedBox(height: 10),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.3,
                children: [
                  for (final w in _options)
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: KeeperColors.nightBlue,
                        foregroundColor: KeeperColors.creamGold,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(
                            color: KeeperColors.shieldTop,
                          ),
                        ),
                      ),
                      onPressed: () => _step(w, complete),
                      child: Text(
                        w,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Mistakes: $_mistakes',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: KeeperColors.mist,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 3. Giant Slayer (David's Sling) — Knock down missing verse words with 5 smooth stones.
class GiantSlayerGameScreen extends StatefulWidget {
  const GiantSlayerGameScreen({super.key, required this.game});
  final GameDefinition game;

  @override
  State<GiantSlayerGameScreen> createState() => _GiantSlayerGameScreenState();
}

class _GiantSlayerGameScreenState extends State<GiantSlayerGameScreen> {
  final _rng = math.Random();
  int _round = 0;
  static const int _totalRounds = 10;
  int _stonesLeft = 7;
  int _score = 0;
  late Verse _verse;
  late String _missingWord;
  late List<String> _promptWords;
  late int _blankIdx;
  late List<String> _targets;

  @override
  void initState() {
    super.initState();
    _loadRound();
  }

  void _loadRound() {
    final pool = List<Verse>.from(VerseBank.all)..shuffle(_rng);
    _verse = pool.first;
    _promptWords = _verse.text.split(' ');
    _blankIdx = _promptWords.length ~/ 2;
    _missingWord = _promptWords[_blankIdx];
    final decoys = pool
        .skip(1)
        .take(3)
        .map((v) => v.text.split(' ').firstWhere((w) => w.length >= 4, orElse: () => 'Truth'))
        .toList();
    _targets = [_missingWord, ...decoys]..shuffle(_rng);
  }

  void _sling(String word, void Function(int) complete) {
    if (_stonesLeft <= 0) return;
    final hit = word == _missingWord;
    if (hit) {
      KeeperSfx.instance.whooshUp();
      KeeperSfx.instance.chime();
    } else {
      KeeperSfx.instance.shatter();
    }
    setState(() {
      if (hit) {
        _score += 20;
      } else {
        _stonesLeft = math.max(0, _stonesLeft - 1);
      }
    });
    if (hit || _stonesLeft == 0) {
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        if (_round + 1 >= _totalRounds || _stonesLeft == 0) {
          complete(math.max(20, _score + _stonesLeft * 4));
        } else {
          setState(() {
            _round++;
            _loadRound();
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameSessionHost(
      game: widget.game,
      verse: _verse,
      howToPlay:
          'Aim your stone! Tap the target shield carrying the missing word from the verse before you run out of 5 smooth stones.',
      bodyBuilder: (context, complete) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KeeperGameHud(
                roundLabel: 'Round ${_round + 1} / $_totalRounds',
                progress: (_round + 1) / _totalRounds,
                extraBadge: '$_stonesLeft stones',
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
                child: Column(
                  children: [
                    Text(
                      _verse.reference,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: KeeperColors.lampGold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      [
                        for (var i = 0; i < _promptWords.length; i++)
                          i == _blankIdx ? '_____' : _promptWords[i],
                      ].join(' '),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16.5,
                        height: 1.45,
                        fontWeight: FontWeight.w700,
                        color: KeeperColors.creamGold,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.0,
                children: [
                  for (final t in _targets)
                    Material(
                      color: KeeperColors.midnight,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _sling(t, complete),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: KeeperColors.lampGold.withValues(alpha: 0.55),
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            t,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              color: KeeperColors.creamGold,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 5; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Icon(
                        Icons.circle,
                        size: 16,
                        color: i < _stonesLeft
                            ? KeeperColors.lampGold
                            : KeeperColors.nightBlue,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 4. Ark Keeper (Ark Loader) — Tap matching Reference & Truth pairs onto the Ark.
class ArkKeeperGameScreen extends StatefulWidget {
  const ArkKeeperGameScreen({super.key, required this.game});
  final GameDefinition game;

  @override
  State<ArkKeeperGameScreen> createState() => _ArkKeeperGameScreenState();
}

class _ArkKeeperGameScreenState extends State<ArkKeeperGameScreen> {
  final _rng = math.Random();
  static const int _totalLevels = 10;
  int _level = 0;
  int _score = 0;
  late List<({String id, String text, bool isRef})> _leftItems;
  late List<({String id, String text, bool isRef})> _rightItems;
  final Map<String, ({String ref, String truth})> _pairMap = {};
  String? _selectedLeftId;
  final Set<String> _loaded = {};

  @override
  void initState() {
    super.initState();
    _setupLevel();
  }

  void _setupLevel() {
    final count = _level < 4 ? 3 : 4;
    final pool = (List<Verse>.from(VerseBank.all)..shuffle(_rng)).take(count).toList();
    _pairMap
      ..clear()
      ..addEntries(pool.map((v) => MapEntry(v.id, (ref: v.reference, truth: v.theme))));
    _leftItems = [
      for (final v in pool) (id: v.id, text: v.reference, isRef: true),
    ]..shuffle(_rng);
    _rightItems = [
      for (final v in pool) (id: v.id, text: v.theme, isRef: false),
    ]..shuffle(_rng);
    _selectedLeftId = null;
    _loaded.clear();
  }

  void _pickRight(String id, void Function(int) complete) {
    if (_selectedLeftId == null || _loaded.contains(id)) return;
    if (_selectedLeftId == id) {
      KeeperSfx.instance.chime();
      setState(() {
        _loaded.add(id);
        _selectedLeftId = null;
        _score += 15;
      });
      final total = _leftItems.length;
      if (_loaded.length == total) {
        Future<void>.delayed(const Duration(milliseconds: 550), () {
          if (!mounted) return;
          if (_level + 1 >= _totalLevels) {
            complete(math.max(25, _score));
          } else {
            setState(() {
              _level++;
              _setupLevel();
            });
          }
        });
      }
    } else {
      KeeperSfx.instance.shatter();
      setState(() {
        _selectedLeftId = null;
        _score = math.max(0, _score - 5);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameSessionHost(
      game: widget.game,
      verse: VerseBank.dailyVerse(),
      howToPlay:
          'Tap a Bible Reference on the left, then tap its matching Kingdom Truth on the right to load the pair onto the Ark.',
      bodyBuilder: (context, complete) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            children: [
              KeeperGameHud(
                roundLabel: 'Level ${_level + 1} / $_totalLevels',
                progress: _loaded.length / _leftItems.length,
                score: _score,
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: KeeperColors.nightBlue,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: KeeperColors.lampGold.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.sailing_rounded,
                            size: 18, color: KeeperColors.lampGold),
                        const SizedBox(width: 6),
                        Text(
                          'Ark Cargo Deck (${_loaded.length}/${_leftItems.length} kept)',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            color: KeeperColors.lampGold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (_loaded.isEmpty)
                      const Text(
                        'Match a Reference + Truth pair below to load it onto the Ark.',
                        style: TextStyle(fontSize: 12, color: KeeperColors.mist),
                      )
                    else
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _loaded.map((id) {
                          final p = _pairMap[id];
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: KeeperColors.truthGreen
                                  .withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(999),
                              border:
                                  Border.all(color: KeeperColors.truthGreen),
                            ),
                            child: Text(
                              '${p?.ref ?? id} • ${p?.truth ?? ''}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: KeeperColors.truthGreen,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        itemCount: _leftItems.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final item = _leftItems[i];
                          final done = _loaded.contains(item.id);
                          final sel = _selectedLeftId == item.id;
                          return _PairCard(
                            label: item.text,
                            selected: sel,
                            done: done,
                            onTap: done
                                ? null
                                : () => setState(() => _selectedLeftId = item.id),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ListView.separated(
                        itemCount: _rightItems.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final item = _rightItems[i];
                          final done = _loaded.contains(item.id);
                          return _PairCard(
                            label: item.text,
                            selected: false,
                            done: done,
                            onTap: done ? null : () => _pickRight(item.id, complete),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PairCard extends StatelessWidget {
  const _PairCard({
    required this.label,
    required this.selected,
    required this.done,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: done
          ? const Color(0xFF16A34A).withValues(alpha: 0.2)
          : (selected ? KeeperColors.lampGold : KeeperColors.nightBlue),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: done
                  ? const Color(0xFF22C55E)
                  : (selected
                      ? KeeperColors.lampGold
                      : KeeperColors.shieldTop),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13.5,
              color: selected ? KeeperColors.ink : KeeperColors.creamGold,
            ),
          ),
        ),
      ),
    );
  }
}
