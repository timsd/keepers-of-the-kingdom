import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/services/keeper_sfx.dart';
import '../../../core/theme/keeper_colors.dart';
import '../../../data/models/game_definition.dart';
import '../../../data/models/verse.dart';
import '../../../data/repositories/verse_bank.dart';
import 'shared/game_hud.dart';
import 'shared/game_scaffold.dart';

/// 1. Truth Test (Categories) — Spot the verse that matches the theme.
class TruthTestGame extends StatefulWidget {
  const TruthTestGame({super.key, required this.game});
  final GameDefinition game;

  @override
  State<TruthTestGame> createState() => _TruthTestGameState();
}

class _TruthTestGameState extends State<TruthTestGame> {
  final _rng = math.Random();
  static const int _totalRounds = 10;
  int _round = 0;
  int _score = 0;
  int _streak = 0;
  late Verse _target;
  late List<Verse> _choices;
  String? _pickedId;

  @override
  void initState() {
    super.initState();
    _nextRound();
  }

  void _nextRound() {
    final pool = List<Verse>.from(VerseBank.all)..shuffle(_rng);
    _target = pool.first;
    final decoys = pool
        .where((v) => v.theme != _target.theme && v.id != _target.id)
        .take(2)
        .toList();
    _choices = [_target, ...decoys]..shuffle(_rng);
    _pickedId = null;
  }

  void _pick(Verse chosen, void Function(int) complete) {
    if (_pickedId != null) return;
    final correct = chosen.id == _target.id;
    setState(() {
      _pickedId = chosen.id;
      if (correct) {
        KeeperSfx.instance.chime();
        _streak++;
        _score += 15 + _streak * 5;
      } else {
        KeeperSfx.instance.shatter();
        _streak = 0;
      }
    });
    Future<void>.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      if (_round + 1 >= _totalRounds) {
        complete(math.max(20, _score));
      } else {
        setState(() {
          _round++;
          _nextRound();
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
          'Read the category prompt at the top and tap the Bible verse that fits that truth. Build a streak across 10 rounds!',
      bodyBuilder: (context, complete) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KeeperGameHud(
                roundLabel: 'Round ${_round + 1} / $_totalRounds',
                progress: (_round + 1) / _totalRounds,
                streak: _streak,
                score: _score,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: KeeperColors.nightBlue,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: KeeperColors.lampGold.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'FIND THE VERSE ABOUT',
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.w800,
                        color: KeeperColors.mist,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _target.theme,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: KeeperColors.lampGold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  itemCount: _choices.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, idx) {
                    final v = _choices[idx];
                    final isPicked = _pickedId == v.id;
                    final isCorrect = v.id == _target.id;
                    Color border = KeeperColors.shieldTop;
                    Color bg = KeeperColors.midnight;
                    if (_pickedId != null) {
                      if (isCorrect) {
                        border = const Color(0xFF16A34A);
                        bg = const Color(0xFF16A34A).withValues(alpha: 0.16);
                      } else if (isPicked) {
                        border = KeeperColors.thornRed;
                        bg = KeeperColors.thornRed.withValues(alpha: 0.16);
                      }
                    }
                    return Material(
                      color: bg,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _pick(v, complete),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: border, width: 1.5),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                v.reference,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                  color: KeeperColors.lampGold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                v.text,
                                style: const TextStyle(
                                  fontSize: 15,
                                  height: 1.4,
                                  color: KeeperColors.creamGold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 2. Watchword (Scriptle) — Guess the 5-letter armor/truth word in 6 tries.
class WatchwordGame extends StatefulWidget {
  const WatchwordGame({super.key, required this.game});
  final GameDefinition game;

  @override
  State<WatchwordGame> createState() => _WatchwordGameState();
}

class _WatchwordGameState extends State<WatchwordGame> {
  static const List<({String word, String clue, String ref})> _bank = [
    (
      word: 'TRUTH',
      clue: 'Stand firm then, with the belt of ___ buckled around your waist.',
      ref: 'Ephesians 6:14',
    ),
    (
      word: 'FAITH',
      clue: 'Take up the shield of ___, to extinguish all flaming arrows.',
      ref: 'Ephesians 6:16',
    ),
    (
      word: 'PEACE',
      clue: 'Feet fitted with the readiness that comes from the gospel of ___.',
      ref: 'Ephesians 6:15',
    ),
    (
      word: 'LIGHT',
      clue: 'Your word is a lamp for my feet, a ___ on my path.',
      ref: 'Psalm 119:105',
    ),
    (
      word: 'ARMOR',
      clue: 'Put on the full ___ of God, so you can take your stand.',
      ref: 'Ephesians 6:11',
    ),
    (
      word: 'SWORD',
      clue: 'Take the helmet of salvation and the ___ of the Spirit.',
      ref: 'Ephesians 6:17',
    ),
    (
      word: 'GRACE',
      clue: 'For it is by ___ you have been saved, through faith.',
      ref: 'Ephesians 2:8',
    ),
    (
      word: 'STAND',
      clue: 'Put on the full armor of God, so that you can take your ___.',
      ref: 'Ephesians 6:11',
    ),
    (
      word: 'HEART',
      clue: 'I have hidden your word in my ___ that I might not sin against you.',
      ref: 'Psalm 119:11',
    ),
    (
      word: 'TRUST',
      clue: '___ in the Lord with all your heart and lean not on your own understanding.',
      ref: 'Proverbs 3:5',
    ),
    (
      word: 'SAVED',
      clue: 'There is no other name under heaven given to mankind by which we must be ___.',
      ref: 'Acts 4:12',
    ),
    (
      word: 'GLORY',
      clue: 'The heavens declare the ___ of God; the skies proclaim the work of his hands.',
      ref: 'Psalm 19:1',
    ),
  ];

  static const int _totalRounds = 10;
  late final List<({String word, String clue, String ref})> _deck =
      List.of(_bank)..shuffle(math.Random());
  int _round = 0;
  int _totalScore = 0;
  late ({String word, String clue, String ref}) _puzzle;
  final List<String> _guesses = [];
  String _current = '';
  String? _status;
  bool _solved = false;

  @override
  void initState() {
    super.initState();
    _puzzle = _deck[_round % _deck.length];
  }

  Map<String, KeeperKeyState> get _keyStates {
    final map = <String, KeeperKeyState>{};
    for (final guess in _guesses) {
      for (var i = 0; i < 5; i++) {
        final ch = guess[i];
        if (_puzzle.word[i] == ch) {
          map[ch] = KeeperKeyState.exact;
        } else if (_puzzle.word.contains(ch)) {
          if (map[ch] != KeeperKeyState.exact) {
            map[ch] = KeeperKeyState.present;
          }
        } else {
          map.putIfAbsent(ch, () => KeeperKeyState.absent);
        }
      }
    }
    return map;
  }

  Color _tileColor(int row, int col) {
    if (row >= _guesses.length) {
      if (row == _guesses.length && col < _current.length) {
        return KeeperColors.nightBlue;
      }
      return KeeperColors.midnight;
    }
    final ch = _guesses[row][col];
    if (_puzzle.word[col] == ch) return const Color(0xFF16A34A);
    if (_puzzle.word.contains(ch)) return KeeperColors.lampGold;
    return KeeperColors.nightBlue.withValues(alpha: 0.65);
  }

  void _onLetter(String ch) {
    if (_solved || _guesses.length >= 6 || _current.length >= 5) return;
    KeeperSfx.instance.tick();
    setState(() {
      _current += ch;
      _status = null;
    });
  }

  void _onBackspace() {
    if (_solved || _current.isEmpty) return;
    KeeperSfx.instance.tick(0.8);
    setState(() => _current = _current.substring(0, _current.length - 1));
  }

  void _submit(void Function(int) complete) {
    if (_solved || _current.length < 5) {
      setState(() => _status = 'Enter all 5 letters first.');
      return;
    }
    final guess = _current;
    setState(() {
      _guesses.add(guess);
      _current = '';
      if (guess == _puzzle.word) {
        _solved = true;
        _status = 'Watchword unlocked!';
        KeeperSfx.instance.chime();
      } else if (_guesses.length >= 6) {
        _status = 'Word was ${_puzzle.word} — next Watchword!';
        KeeperSfx.instance.shatter();
      } else {
        KeeperSfx.instance.tick();
      }
    });
    if (guess == _puzzle.word || _guesses.length >= 6) {
      final pts = guess == _puzzle.word
          ? math.max(10, 35 - (_guesses.length - 1) * 4)
          : 5;
      _totalScore += pts;
      Future<void>.delayed(const Duration(milliseconds: 850), () {
        if (!mounted) return;
        if (_round + 1 >= _totalRounds) {
          complete(math.max(25, _totalScore));
        } else {
          setState(() {
            _round++;
            _puzzle = _deck[_round % _deck.length];
            _guesses.clear();
            _current = '';
            _status = null;
            _solved = false;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameSessionHost(
      game: widget.game,
      verse: VerseBank.dailyVerse(),
      howToPlay:
          'Guess the 5-letter Kingdom Watchword in 6 tries. Green = right letter & spot, Gold = right letter in a different spot.',
      bodyBuilder: (context, complete) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Column(
            children: [
              KeeperGameHud(
                roundLabel: 'Word ${_round + 1}/$_totalRounds • Try ${_guesses.length}/6',
                extraBadge: _puzzle.ref,
                score: _totalScore,
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: KeeperColors.nightBlue,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: KeeperColors.shieldTop),
                ),
                child: Text(
                  _puzzle.clue,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.35,
                    color: KeeperColors.creamGold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 5 / 6,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var r = 0; r < 6; r++)
                          Expanded(
                            child: Row(
                              children: [
                                for (var c = 0; c < 5; c++)
                                  Expanded(
                                    child: Container(
                                      margin: const EdgeInsets.all(3),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: _tileColor(r, c),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: r == _guesses.length &&
                                                  c == _current.length
                                              ? KeeperColors.lampGold
                                              : KeeperColors.shieldTop,
                                        ),
                                      ),
                                      child: Text(
                                        r < _guesses.length
                                            ? _guesses[r][c]
                                            : (r == _guesses.length &&
                                                    c < _current.length
                                                ? _current[c]
                                                : ''),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 20,
                                          color: r < _guesses.length &&
                                                  _tileColor(r, c) ==
                                                      KeeperColors.lampGold
                                              ? KeeperColors.ink
                                              : KeeperColors.creamGold,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_status != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _status!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: KeeperColors.lampGold,
                    ),
                  ),
                ),
              KeeperKeyboard(
                onLetter: _onLetter,
                onBackspace: _onBackspace,
                onEnter: () => _submit(complete),
                showEnter: true,
                keyStates: _keyStates,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 3. Rebuild the Wall (Scripture Sort) — Snap verse words into order with Reveal Word hints.
class RebuildWallGame extends StatefulWidget {
  const RebuildWallGame({super.key, required this.game});
  final GameDefinition game;

  @override
  State<RebuildWallGame> createState() => _RebuildWallGameState();
}

class _RebuildWallGameState extends State<RebuildWallGame> {
  final _rng = math.Random();
  static const int _totalRounds = 10;
  int _round = 0;
  int _score = 0;
  int _mistakes = 0;
  int _hintsUsed = 0;
  int _hintsLeft = 4;
  late Verse _verse;
  late List<String> _words;
  late List<int> _availableIndices;
  final List<String> _placed = [];

  @override
  void initState() {
    super.initState();
    _loadRound();
  }

  void _loadRound() {
    final pool = VerseBank.all
        .where((v) => v.text.split(' ').length <= 16)
        .toList()
      ..shuffle(_rng);
    _verse = pool.first;
    _words = _verse.text.split(' ');
    _availableIndices = List.generate(_words.length, (i) => i)..shuffle(_rng);
    _placed.clear();
  }

  void _tapWord(int wordIdx, void Function(int) complete) {
    final expected = _words[_placed.length];
    if (_words[wordIdx] == expected) {
      KeeperSfx.instance.tick();
      setState(() {
        _availableIndices.remove(wordIdx);
        _placed.add(_words[wordIdx]);
        _score += 10;
      });
      if (_placed.length == _words.length) {
        KeeperSfx.instance.chime();
        Future<void>.delayed(const Duration(milliseconds: 550), () {
          if (!mounted) return;
          if (_round + 1 >= _totalRounds) {
            complete(math.max(25, _score));
          } else {
            setState(() {
              _round++;
              _loadRound();
            });
          }
        });
      }
    } else {
      KeeperSfx.instance.shatter();
      setState(() {
        _mistakes++;
        _score = math.max(0, _score - 5);
      });
    }
  }

  void _revealNext(void Function(int) complete) {
    if (_hintsLeft <= 0 || _placed.length >= _words.length) return;
    final expected = _words[_placed.length];
    final idx = _availableIndices.firstWhere(
      (i) => _words[i] == expected,
      orElse: () => _availableIndices.first,
    );
    setState(() {
      _hintsLeft--;
      _hintsUsed++;
      _availableIndices.remove(idx);
      _placed.add(_words[idx]);
    });
    if (_placed.length == _words.length) {
      Future<void>.delayed(const Duration(milliseconds: 550), () {
        if (!mounted) return;
        if (_round + 1 >= _totalRounds) {
          complete(math.max(20, _score));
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
          'Tap words from Available Words in exact Scripture order to rebuild the verse wall. Stuck? Tap Reveal Word.',
      bodyBuilder: (context, complete) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KeeperGameHud(
                roundLabel: 'Round ${_round + 1} of $_totalRounds',
                progress: _placed.length / _words.length,
                score: _score,
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  '${_verse.reference}  •  ${_placed.length} / ${_words.length} words',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: KeeperColors.lampGold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Your Answer',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: KeeperColors.mist,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                constraints: const BoxConstraints(minHeight: 110),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: KeeperColors.midnight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: KeeperColors.shieldTop),
                ),
                child: _placed.isEmpty
                    ? const Center(
                        child: Text(
                          'Tap the first word below...',
                          style: TextStyle(color: KeeperColors.mist),
                        ),
                      )
                    : Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final w in _placed)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF16A34A)
                                    .withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFF16A34A),
                                ),
                              ),
                              child: Text(
                                w,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: KeeperColors.creamGold,
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Available Words',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: KeeperColors.mist,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final idx in _availableIndices)
                        ActionChip(
                          backgroundColor: KeeperColors.nightBlue,
                          side: const BorderSide(
                            color: KeeperColors.shieldTop,
                          ),
                          label: Text(
                            _words[idx],
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: KeeperColors.creamGold,
                            ),
                          ),
                          onPressed: () => _tapWord(idx, complete),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: KeeperColors.lampGold,
                    foregroundColor: KeeperColors.ink,
                  ),
                  onPressed:
                      _hintsLeft > 0 ? () => _revealNext(complete) : null,
                  icon: const Icon(Icons.lightbulb_rounded, size: 18),
                  label: Text('Reveal Word ($_hintsLeft left)'),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text(
                    'Mistakes: $_mistakes',
                    style: const TextStyle(
                      fontSize: 12,
                      color: KeeperColors.thornRed,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Hints: $_hintsUsed',
                    style: const TextStyle(
                      fontSize: 12,
                      color: KeeperColors.lampGold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Score: $_score',
                    style: const TextStyle(
                      fontSize: 12,
                      color: KeeperColors.ember,
                      fontWeight: FontWeight.w700,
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

/// 4. Sower's Field (Beat the Thorns) — Spell missing verse words before thorns take over.
class SowersFieldGame extends StatefulWidget {
  const SowersFieldGame({super.key, required this.game});
  final GameDefinition game;

  @override
  State<SowersFieldGame> createState() => _SowersFieldGameState();
}

class _SowersFieldGameState extends State<SowersFieldGame> {
  final _rng = math.Random();
  static const int _totalRounds = 10;
  int _round = 0;
  int _score = 0;
  int _thornsLeft = 7;
  late Verse _verse;
  late List<String> _words;
  late int _targetWordIdx;
  late String _targetClean;
  final Set<String> _guessed = {};

  @override
  void initState() {
    super.initState();
    _loadRound();
  }

  void _loadRound() {
    final pool = List<Verse>.from(VerseBank.all)..shuffle(_rng);
    _verse = pool.first;
    _words = _verse.text.split(' ');
    var bestIdx = 0;
    var bestLen = 0;
    for (var i = 0; i < _words.length; i++) {
      final clean = _words[i].replaceAll(RegExp(r'[^A-Za-z]'), '').toUpperCase();
      if (clean.length >= 4 && clean.length <= 9 && clean.length > bestLen) {
        bestLen = clean.length;
        bestIdx = i;
      }
    }
    _targetWordIdx = bestIdx;
    _targetClean =
        _words[bestIdx].replaceAll(RegExp(r'[^A-Za-z]'), '').toUpperCase();
    _guessed.clear();
    if (_targetClean.length >= 4) {
      // Pre-reveal first & last letter just like Beat the Thorns.
      _guessed.add(_targetClean[0]);
      _guessed.add(_targetClean[_targetClean.length - 1]);
    }
  }

  bool get _wordSolved =>
      _targetClean.split('').every((ch) => _guessed.contains(ch));

  void _onLetter(String ch, void Function(int) complete) {
    if (_guessed.contains(ch) || _wordSolved || _thornsLeft <= 0) return;
    setState(() {
      _guessed.add(ch);
      if (_targetClean.contains(ch)) {
        KeeperSfx.instance.tick();
        _score += 8;
      } else {
        KeeperSfx.instance.shatter();
        _thornsLeft = math.max(0, _thornsLeft - 1);
      }
    });
    if (_wordSolved || _thornsLeft == 0) {
      if (_wordSolved) KeeperSfx.instance.chime();
      Future<void>.delayed(const Duration(milliseconds: 650), () {
        if (!mounted) return;
        if (_round + 1 >= _totalRounds || _thornsLeft == 0) {
          complete(math.max(20, _score + _thornsLeft * 3));
        } else {
          setState(() {
            _round++;
            _thornsLeft = math.min(9, _thornsLeft + 2);
            _loadRound();
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyStates = <String, KeeperKeyState>{
      for (final ch in _guessed)
        ch: _targetClean.contains(ch)
            ? KeeperKeyState.exact
            : KeeperKeyState.absent,
    };

    return GameSessionHost(
      game: widget.game,
      verse: _verse,
      howToPlay:
          'Spell the missing word in the Scripture verse using the keyboard before all fiery darts break your defense (Eph 6:16)!',
      bodyBuilder: (context, complete) {
        final lastWrong =
            _guessed.isNotEmpty && !_targetClean.contains(_guessed.last);
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Column(
            children: [
              KeeperGameHud(
                roundLabel: '${_round + 1} / $_totalRounds',
                progress: (_round + (_wordSolved ? 1 : 0)) / _totalRounds,
                extraBadge: '$_thornsLeft darts left',
                score: _score,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 9; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Icon(
                        i < _thornsLeft
                            ? Icons.local_fire_department_rounded
                            : Icons.shield_rounded,
                        size: 18,
                        color: i < _thornsLeft
                            ? KeeperColors.thornRed
                            : KeeperColors.truthGreen.withValues(alpha: 0.7),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: KeeperColors.nightBlue,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: KeeperColors.shieldTop),
                ),
                child: Column(
                  children: [
                    Text(
                      _verse.reference.toUpperCase(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                        color: KeeperColors.lampGold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text.rich(
                      TextSpan(
                        children: [
                          for (var i = 0; i < _words.length; i++)
                            TextSpan(
                              text: i == _targetWordIdx
                                  ? '${_wordSolved ? _words[i] : '_____'} '
                                  : '${_words[i]} ',
                              style: TextStyle(
                                fontSize: 17,
                                height: 1.45,
                                fontWeight: i == _targetWordIdx
                                    ? FontWeight.w900
                                    : FontWeight.w600,
                                color: i == _targetWordIdx
                                    ? (_wordSolved
                                        ? const Color(0xFF22C55E)
                                        : (lastWrong
                                            ? KeeperColors.thornRed
                                            : KeeperColors.lampGold))
                                    : (i < _targetWordIdx
                                        ? const Color(0xFF4ADE80)
                                        : KeeperColors.creamGold),
                              ),
                            ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: KeeperColors.midnight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: KeeperColors.lampGold.withValues(alpha: 0.45),
                  ),
                ),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final ch in _targetClean.split(''))
                      Container(
                        width: 34,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _guessed.contains(ch)
                              ? KeeperColors.nightBlue
                              : KeeperColors.ink,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _guessed.contains(ch)
                                ? KeeperColors.lampGold
                                : KeeperColors.shieldTop,
                          ),
                        ),
                        child: Text(
                          _guessed.contains(ch) ? ch : '',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                            color: KeeperColors.creamGold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Spacer(),
              KeeperKeyboard(
                onLetter: (ch) => _onLetter(ch, complete),
                keyStates: keyStates,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 5. Keyring (Memory Match) — Flip cards to pair each Reference with its Truth.
class KeyringGame extends StatefulWidget {
  const KeyringGame({super.key, required this.game});
  final GameDefinition game;

  @override
  State<KeyringGame> createState() => _KeyringGameState();
}

class _KeyringGameState extends State<KeyringGame> {
  final _rng = math.Random();
  static const int _totalRounds = 10;
  int _round = 0;
  int _moves = 0;
  int _score = 0;
  late List<({String pairId, String label, bool isRef})> _cards;
  final Set<int> _flipped = {};
  final Set<String> _matched = {};
  bool _locking = false;

  @override
  void initState() {
    super.initState();
    _setupRound();
  }

  void _setupRound() {
    final pairCount = _round < 4 ? 3 : 4;
    final pool = (List<Verse>.from(VerseBank.all)..shuffle(_rng))
        .take(pairCount)
        .toList();
    _cards = [
      for (final v in pool) (pairId: v.id, label: v.reference, isRef: true),
      for (final v in pool) (pairId: v.id, label: v.theme, isRef: false),
    ]..shuffle(_rng);
    _flipped.clear();
    _matched.clear();
    _locking = false;
  }

  void _tapCard(int idx, void Function(int) complete) {
    if (_locking ||
        _flipped.contains(idx) ||
        _matched.contains(_cards[idx].pairId)) {
      return;
    }
    KeeperSfx.instance.tick();
    setState(() => _flipped.add(idx));
    if (_flipped.length == 2) {
      _locking = true;
      _moves++;
      final list = _flipped.toList();
      final a = _cards[list[0]];
      final b = _cards[list[1]];
      if (a.pairId == b.pairId) {
        KeeperSfx.instance.chime();
        _matched.add(a.pairId);
        _score += 20;
        _flipped.clear();
        _locking = false;
        final pairCount = _round < 4 ? 3 : 4;
        if (_matched.length == pairCount) {
          Future<void>.delayed(const Duration(milliseconds: 550), () {
            if (!mounted) return;
            if (_round + 1 >= _totalRounds) {
              complete(math.max(25, _score - _moves));
            } else {
              setState(() {
                _round++;
                _setupRound();
              });
            }
          });
        }
      } else {
        Future<void>.delayed(const Duration(milliseconds: 700), () {
          if (!mounted) return;
          setState(() {
            _flipped.clear();
            _locking = false;
          });
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pairCount = _round == 0 ? 4 : 5;
    return GameSessionHost(
      game: widget.game,
      verse: VerseBank.dailyVerse(),
      howToPlay:
          'Flip two cards at a time to pair each Bible Reference with its matching Kingdom Truth.',
      bodyBuilder: (context, complete) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: Column(
            children: [
              KeeperGameHud(
                roundLabel: 'Round ${_round + 1} of $_totalRounds',
                progress: _matched.length / pairCount,
                extraBadge: 'Moves: $_moves',
                score: _score,
              ),
              const SizedBox(height: 14),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.65,
                  ),
                  itemCount: _cards.length,
                  itemBuilder: (context, idx) {
                    final c = _cards[idx];
                    final isOpen =
                        _flipped.contains(idx) || _matched.contains(c.pairId);
                    final isMatched = _matched.contains(c.pairId);
                    return Material(
                      color: isMatched
                          ? const Color(0xFF16A34A).withValues(alpha: 0.22)
                          : (isOpen
                              ? KeeperColors.lampGold
                              : KeeperColors.nightBlue),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => _tapCard(idx, complete),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isMatched
                                  ? const Color(0xFF22C55E)
                                  : KeeperColors.shieldTop,
                            ),
                          ),
                          child: isOpen
                              ? Text(
                                  c.label,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5,
                                    color: isMatched
                                        ? KeeperColors.creamGold
                                        : KeeperColors.ink,
                                  ),
                                )
                              : const Icon(
                                  Icons.shield_rounded,
                                  color: KeeperColors.lampGold,
                                  size: 26,
                                ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
