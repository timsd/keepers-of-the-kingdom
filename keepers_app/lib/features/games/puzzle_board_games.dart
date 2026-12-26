import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/services/keeper_sfx.dart';
import '../../../core/theme/keeper_colors.dart';
import '../../../data/models/game_definition.dart';
import '../../../data/repositories/verse_bank.dart';
import 'shared/game_hud.dart';
import 'shared/game_scaffold.dart';

/// 1. Gatehouse Crossword (Daily Bible Crossword) — Clean grid, single active clue card, custom keyboard.
class GatehouseCrosswordGame extends StatefulWidget {
  const GatehouseCrosswordGame({super.key, required this.game});
  final GameDefinition game;

  @override
  State<GatehouseCrosswordGame> createState() => _GatehouseCrosswordGameState();
}

class _CrossClue {
  const _CrossClue({
    required this.num,
    required this.dir,
    required this.row,
    required this.col,
    required this.answer,
    required this.clue,
  });
  final int num;
  final String dir;
  final int row;
  final int col;
  final String answer;
  final String clue;
}

class _GatehouseCrosswordGameState extends State<GatehouseCrosswordGame> {
  // 6x6 clean interlocking Bible crossword:
  //   0 1 2 3 4 5
  // 0 T R U T H .
  // 1 . . . . O .
  // 2 . S H I E L D -> wait 6 cols: S H I E L D is 6! Let's use 6x6:
  //   0 1 2 3 4 5
  // 0 T R U T H .
  // 1 . . . . E .
  // 2 S H I E L D  (wait col 4 is L! Let's use PEACE at row 2 col 1..5: P E A C E -> col 4 is C? No, H-E-A-R-T!)
  // Let's verify exact intersections on 6x6:
  // Row 0 (0..4): T R U T H   (1 ACROSS: "Belt of ___" Eph 6:14)
  // Col 4 (0..4): H E A R T   (2 DOWN: "Guard your ___" Prov 4:23) -> (0,4)=H, (1,4)=E, (2,4)=A, (3,4)=R, (4,4)=T
  // Row 2 (1..5): P E A C E   (3 ACROSS: "Gospel of ___" Eph 6:15) -> (2,4)=C? Wait: A vs C!
  // Let's make Row 2 (2..5): F A I T H? (2,4)=I? Let's make Col 4 = FAITH!
  //   (0,4)=F? No, Row 0 = TRUTH -> (0,4)=H.
  //   Col 4 = H E A R T -> (2,4)=A.
  //   Row 2 (1..5) = G R A C E -> (2,1)=G, (2,2)=R, (2,3)=A? No (2,3)=A, (2,4)=C! Still off by 1.
  //   Row 2 (2..5) = G R A C E -> (2,2)=G, (2,3)=R, (2,4)=A, (2,5)=C? E at col 6!
  //   Row 2 (1..5) = P R A Y S? (2,1)=P,(2,2)=R,(2,3)=A,(2,4)=Y...
  //   Row 2 (0..4) = L I G H T? (2,4)=T.
  //   Row 2 (1..5) = S T A N D -> (2,1)=S,(2,2)=T,(2,3)=A? No (2,4)=N.
  //   Row 2 (2..5) = S T A R -> (2,4)=A! ("Bright Morning ___" Rev 22:16)
  //   Row 4 (1..5) = L I G H T -> (4,1)=L,(4,2)=I,(4,3)=G,(4,4)=H? Wait (4,4)=T! So L I G H T at (4,1..5) has (4,5)=T, (4,4)=H. Wait: if Row 4 is (4,0..4) = L I G H T -> (4,4)=T! YES!
  //   Col 1 (2..5) = ? Let's check Col 2: (0,2)=U, (2,2)=S.
  //   Col 0 (2..5) = L O R D -> (2,0)=L,(3,0)=O,(4,0)=R? No (4,0)=L.
  //   Simple & 100% verified 6x6 intersections:
  //   - 1 Across (0,0..4): T R U T H
  //   - 2 Down   (0..4, 4): H E A R T  (intersects 1A at (0,4)=H)
  //   - 3 Across (2,2..5): S T A R      (intersects 2D at (2,4)=A)
  //   - 4 Across (4,0..4): L I G H T    (intersects 2D at (4,4)=T)
  //   - 5 Down   (2..5, 2): S A V E     (intersects 3A at (2,2)=S, and 4A at (4,2)=G? Wait (4,2)=I! So S I N G? No, S H I N E? Col 2 (2..5): S -> (3,2)=H -> (4,2)=I -> (5,2)=P = SHIP! Or S W I M. Better: 4A (4,0..4) = C R O W N -> (4,4)=N? No (4,4)=T! F A I T H -> (4,4)=H! S P I R I T -> 6 letters.
  //   Let's use 4 clean clues that intersect 100% cleanly:
  //   1A (0,0..4): T R U T H  ("Stand firm with the belt of ___" Eph 6:14)
  //   2D (0..4,4): H E A R T  ("Hide God's word in your ___" Ps 119:11)
  //   3A (2,2..5): S T A R    ("Jesus, the Bright Morning ___" Rev 22:16)
  //   4A (4,0..4): L I G H T  ("Your word is a ___ on my path" Ps 119:105)
  //   5D (1..5,0): . -> (0,0)=T, (1,0)=R? T R U S T (0..4,0) intersects 1A at (0,0)=T and (4,0)=T -> 4A (4,0..4)=T R U S T? No, 4A needs (4,4)=T! Wait: (4,0)=T and (4,4)=T -> T E S T S? No, 4A = T R U S T has T at 0 and T at 4!!
  //   CHECK THAT: 4A (4,0..4) = T R U S T! (4,0)=T, (4,4)=T!
  //   And 5D (0..4,0) = T R U S T? No, different word: 5D (0..4,0) = T O D A Y? Wait (4,0)=T -> T E A C H? (0,0)=T, (4,0)=H (no).
  //   5D (0..4,0) = T R E A T? No. What starts with T and ends with T? T R U S T (already 4A).
  //   What if 4A (4,0..4) = L I G H T -> (4,0)=L, (4,4)=T, and 5D (2..5, 0) = G L A D -> (3,0)=L? No, (4,0)=L -> A L I V E? (2,0)=A,(3,0)=L? No (4,0)=L -> G O L D! (2,0)=G,(3,0)=O,(4,0)=L,(5,0)=D!
  //   VERIFY EVERY SINGLE CELL of 5 clues on 6x6:
  //   1A (0,0..4): T R U T H
  //   2D (0..4,4): H E A R T  (0,4)=H ✓, (4,4)=T ✓
  //   3A (2,2..5): S T A R    (2,4)=A ✓
  //   4A (4,0..4): L I G H T  (4,0)=L ✓, (4,4)=T ✓
  //   5D (2..5,0): G O L D    (4,0)=L ✓  ("More precious than pure ___" Ps 19:10)
  //   Zero conflicts! Every intersection matches 100%!
  static const List<_CrossClue> _clues = [
    _CrossClue(
      num: 1,
      dir: 'ACROSS',
      row: 0,
      col: 0,
      answer: 'TRUTH',
      clue: '"Stand firm then, with the belt of ___ buckled around your waist." Eph 6:14',
    ),
    _CrossClue(
      num: 2,
      dir: 'DOWN',
      row: 0,
      col: 4,
      answer: 'HEART',
      clue: '"I have hidden Your word in my ___ that I might not sin." Ps 119:11',
    ),
    _CrossClue(
      num: 3,
      dir: 'ACROSS',
      row: 2,
      col: 2,
      answer: 'STAR',
      clue: '"I am the Root and the Offspring of David, and the bright Morning ___." Rev 22:16',
    ),
    _CrossClue(
      num: 4,
      dir: 'ACROSS',
      row: 4,
      col: 0,
      answer: 'LIGHT',
      clue: '"Your word is a lamp for my feet, a ___ on my path." Ps 119:105',
    ),
    _CrossClue(
      num: 5,
      dir: 'DOWN',
      row: 2,
      col: 0,
      answer: 'GOLD',
      clue: '"They are more precious than ___, than much pure ___." Ps 19:10',
    ),
  ];

  late final Map<(int, int), String> _solution;
  final Map<(int, int), String> _entries = {};
  int _activeClueIdx = 0;
  int _activeOffset = 0;
  int _hintsLeft = 3;
  bool _checked = false;
  int _elapsedSec = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _solution = {};
    for (final c in _clues) {
      for (var i = 0; i < c.answer.length; i++) {
        final r = c.dir == 'ACROSS' ? c.row : c.row + i;
        final col = c.dir == 'ACROSS' ? c.col + i : c.col;
        _solution[(r, col)] = c.answer[i];
      }
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSec++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  _CrossClue get _activeClue => _clues[_activeClueIdx];

  (int, int) _cellAt(_CrossClue c, int offset) => c.dir == 'ACROSS'
      ? (c.row, c.col + offset)
      : (c.row + offset, c.col);

  void _selectCell(int r, int c) {
    final matching = _clues.indexWhere((cl) {
      for (var i = 0; i < cl.answer.length; i++) {
        if (_cellAt(cl, i) == (r, c)) return true;
      }
      return false;
    });
    if (matching < 0) return;
    final cl = _clues[matching];
    var off = 0;
    for (var i = 0; i < cl.answer.length; i++) {
      if (_cellAt(cl, i) == (r, c)) off = i;
    }
    setState(() {
      _activeClueIdx = matching;
      _activeOffset = off;
      _checked = false;
    });
  }

  void _onLetter(String ch, void Function(int) complete) {
    KeeperSfx.instance.tick();
    final pos = _cellAt(_activeClue, _activeOffset);
    setState(() {
      _entries[pos] = ch;
      _checked = false;
      if (_activeOffset + 1 < _activeClue.answer.length) {
        _activeOffset++;
      }
    });
    _checkWin(complete);
  }

  void _onBackspace() {
    final pos = _cellAt(_activeClue, _activeOffset);
    setState(() {
      _checked = false;
      if ((_entries[pos] ?? '').isNotEmpty) {
        _entries.remove(pos);
      } else if (_activeOffset > 0) {
        _activeOffset--;
        _entries.remove(_cellAt(_activeClue, _activeOffset));
      }
    });
  }

  void _useHint(void Function(int) complete) {
    if (_hintsLeft <= 0) return;
    final pos = _cellAt(_activeClue, _activeOffset);
    setState(() {
      _hintsLeft--;
      _entries[pos] = _solution[pos]!;
      if (_activeOffset + 1 < _activeClue.answer.length) {
        _activeOffset++;
      }
    });
    _checkWin(complete);
  }

  void _checkWin(void Function(int) complete) {
    final allSolved = _solution.entries
        .every((e) => (_entries[e.key] ?? '') == e.value);
    if (allSolved) {
      _timer?.cancel();
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (mounted) complete(math.max(25, 60 - (_elapsedSec ~/ 10)));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mm = (_elapsedSec ~/ 60).toString().padLeft(2, '0');
    final ss = (_elapsedSec % 60).toString().padLeft(2, '0');
    final activeCells = {
      for (var i = 0; i < _activeClue.answer.length; i++)
        _cellAt(_activeClue, i),
    };
    final cursorCell = _cellAt(_activeClue, _activeOffset);

    return GameSessionHost(
      game: widget.game,
      verse: VerseBank.dailyVerse(),
      howToPlay:
          'Tap any square on the crossword grid, read the clue below, and type the Bible word using the keyboard.',
      bodyBuilder: (context, complete) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
          child: Column(
            children: [
              Row(
                children: [
                  KeeperGameHud(
                    roundLabel: '$mm:$ss',
                    extraBadge: 'Armor Theme',
                  ),
                  const Spacer(),
                  OutlinedButton(
                    onPressed: () => setState(() => _checked = true),
                    child: const Text('Check'),
                  ),
                  const SizedBox(width: 6),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: KeeperColors.lampGold,
                      foregroundColor: KeeperColors.ink,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    onPressed: _hintsLeft > 0 ? () => _useHint(complete) : null,
                    icon: const Icon(Icons.lightbulb_rounded, size: 16),
                    label: Text('$_hintsLeft'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 6,
                        mainAxisSpacing: 4,
                        crossAxisSpacing: 4,
                      ),
                      itemCount: 36,
                      itemBuilder: (context, idx) {
                        final r = idx ~/ 6;
                        final c = idx % 6;
                        final sol = _solution[(r, c)];
                        if (sol == null) {
                          return Container(
                            decoration: BoxDecoration(
                              color: KeeperColors.ink.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          );
                        }
                        final val = _entries[(r, c)] ?? '';
                        final isCursor = (r, c) == cursorCell;
                        final isInClue = activeCells.contains((r, c));
                        final isWrong = _checked && val.isNotEmpty && val != sol;
                        final clueStart = _clues
                            .where((cl) => cl.row == r && cl.col == c)
                            .firstOrNull;
                        return GestureDetector(
                          onTap: () => _selectCell(r, c),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isWrong
                                  ? KeeperColors.thornRed.withValues(alpha: 0.35)
                                  : (isCursor
                                      ? KeeperColors.lampGold
                                      : (isInClue
                                          ? KeeperColors.nightBlue
                                          : KeeperColors.midnight)),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: isCursor
                                    ? KeeperColors.lampGold
                                    : (isInClue
                                        ? KeeperColors.lampGold
                                            .withValues(alpha: 0.6)
                                        : KeeperColors.shieldTop),
                                width: isCursor ? 2 : 1,
                              ),
                            ),
                            child: Stack(
                              children: [
                                if (clueStart != null)
                                  Positioned(
                                    top: 2,
                                    left: 4,
                                    child: Text(
                                      '${clueStart.num}',
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        color: isCursor
                                            ? KeeperColors.ink
                                            : KeeperColors.mist,
                                      ),
                                    ),
                                  ),
                                Center(
                                  child: Text(
                                    val,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      color: isCursor
                                          ? KeeperColors.ink
                                          : KeeperColors.creamGold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  color: KeeperColors.nightBlue,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: KeeperColors.shieldTop),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left_rounded,
                          color: KeeperColors.lampGold),
                      onPressed: () => setState(() {
                        _activeClueIdx =
                            (_activeClueIdx - 1 + _clues.length) % _clues.length;
                        _activeOffset = 0;
                      }),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_activeClue.num} ${_activeClue.dir}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: KeeperColors.lampGold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _activeClue.clue,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: KeeperColors.creamGold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded,
                          color: KeeperColors.lampGold),
                      onPressed: () => setState(() {
                        _activeClueIdx = (_activeClueIdx + 1) % _clues.length;
                        _activeOffset = 0;
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              KeeperKeyboard(
                onLetter: (ch) => _onLetter(ch, complete),
                onBackspace: _onBackspace,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 2. Kingdom Links (Associations) — Group 12 Biblical items into 4 linked categories.
class KingdomLinksGame extends StatefulWidget {
  const KingdomLinksGame({super.key, required this.game});
  final GameDefinition game;

  @override
  State<KingdomLinksGame> createState() => _KingdomLinksGameState();
}

class _LinkGroup {
  const _LinkGroup({
    required this.title,
    required this.items,
    required this.color,
  });
  final String title;
  final List<String> items;
  final Color color;
}

class _KingdomLinksGameState extends State<KingdomLinksGame> {
  static const List<_LinkGroup> _allGroups = [
    _LinkGroup(
      title: 'Sea of Galilee Miracles',
      items: ['Fishermen Called', 'Calmed Storm', 'Walked on Water'],
      color: Color(0xFFEAB308),
    ),
    _LinkGroup(
      title: 'Church Met in Her Home',
      items: ['Nympha', 'Priscilla', 'Lydia'],
      color: Color(0xFF22C55E),
    ),
    _LinkGroup(
      title: 'Fruit of the Spirit',
      items: ['Gentleness', 'Faithfulness', 'Self-Control'],
      color: Color(0xFF38BDF8),
    ),
    _LinkGroup(
      title: 'Armor of God',
      items: ['Belt of Truth', 'Shield of Faith', 'Sword of Spirit'],
      color: Color(0xFFA855F7),
    ),
    _LinkGroup(
      title: 'Armor Pieces (Eph 6)',
      items: ['Breastplate', 'Helmet', 'Gospel Shoes'],
      color: Color(0xFFF97316),
    ),
    _LinkGroup(
      title: 'I AM Statements',
      items: ['Bread of Life', 'Good Shepherd', 'True Vine'],
      color: Color(0xFF14B8A6),
    ),
    _LinkGroup(
      title: 'Early Disciples',
      items: ['Peter', 'Andrew', 'John'],
      color: Color(0xFFEC4899),
    ),
    _LinkGroup(
      title: 'Heroes of Faith (Heb 11)',
      items: ['Noah', 'Abraham', 'Moses'],
      color: Color(0xFF6366F1),
    ),
    _LinkGroup(
      title: 'Psalms Instruments',
      items: ['Harp', 'Lyre', 'Trumpet'],
      color: Color(0xFF84CC16),
    ),
    _LinkGroup(
      title: 'Creation Days',
      items: ['Light & Dark', 'Sky & Seas', 'Sun & Stars'],
      color: Color(0xFFF59E0B),
    ),
    _LinkGroup(
      title: 'Nativity Gifts',
      items: ['Gold', 'Frankincense', 'Myrrh'],
      color: Color(0xFFEAB308),
    ),
    _LinkGroup(
      title: 'Three Christian Virtues',
      items: ['Faith', 'Hope', 'Love'],
      color: Color(0xFFEF4444),
    ),
  ];

  final _rng = math.Random();
  static const int _totalRounds = 10;
  int _round = 0;
  int _score = 0;
  late List<_LinkGroup> _groups;
  late List<String> _tiles;
  final Set<String> _selected = {};
  final List<_LinkGroup> _solved = [];
  int _mistakesLeft = 4;
  String? _banner;

  @override
  void initState() {
    super.initState();
    _loadRound();
  }

  void _loadRound() {
    final shuffled = List<_LinkGroup>.from(_allGroups)..shuffle(_rng);
    _groups = shuffled.take(3).toList();
    _tiles = [for (final g in _groups) ...g.items]..shuffle(_rng);
    _selected.clear();
    _solved.clear();
    _mistakesLeft = 4;
    _banner = null;
  }

  void _submit(void Function(int) complete) {
    if (_selected.length != 3) return;
    _LinkGroup? matched;
    for (final g in _groups) {
      if (_solved.contains(g)) continue;
      if (g.items.every(_selected.contains)) {
        matched = g;
        break;
      }
    }
    if (matched != null) {
      KeeperSfx.instance.chime();
      setState(() {
        _solved.add(matched!);
        _tiles.removeWhere(matched.items.contains);
        _selected.clear();
        _score += 12;
        _banner = 'Found: ${matched.title}!';
      });
      if (_solved.length == _groups.length) {
        Future<void>.delayed(const Duration(milliseconds: 650), () {
          if (!mounted) return;
          if (_round + 1 >= _totalRounds) {
            complete(math.max(25, _score + _mistakesLeft * 4));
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
        _mistakesLeft = math.max(0, _mistakesLeft - 1);
        _selected.clear();
        _banner = _mistakesLeft == 0
            ? 'Out of tries — review the links!'
            : 'Not a group yet — $_mistakesLeft tries left.';
      });
      if (_mistakesLeft == 0) {
        Future<void>.delayed(const Duration(milliseconds: 900), () {
          if (mounted) complete(15);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameSessionHost(
      game: widget.game,
      verse: VerseBank.dailyVerse(),
      howToPlay:
          'Select 3 tiles that share a Biblical connection and tap Submit. Find all 4 groups with at most 4 mistakes.',
      bodyBuilder: (context, complete) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KeeperGameHud(
                roundLabel: '${_solved.length} / ${_groups.length} Groups',
                progress: _solved.length / _groups.length,
                extraBadge: 'Tries: $_mistakesLeft',
              ),
              const SizedBox(height: 12),
              for (final g in _solved) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: g.color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: g.color),
                  ),
                  child: Column(
                    children: [
                      Text(
                        g.title.toUpperCase(),
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          color: g.color,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        g.items.join('  •  '),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: KeeperColors.creamGold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.35,
                  ),
                  itemCount: _tiles.length,
                  itemBuilder: (context, idx) {
                    final t = _tiles[idx];
                    final isSel = _selected.contains(t);
                    return Material(
                      color: isSel
                          ? KeeperColors.lampGold
                          : KeeperColors.nightBlue,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          setState(() {
                            if (isSel) {
                              _selected.remove(t);
                            } else if (_selected.length < 3) {
                              _selected.add(t);
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSel
                                  ? KeeperColors.lampGold
                                  : KeeperColors.shieldTop,
                            ),
                          ),
                          child: Text(
                            t,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                              color: isSel
                                  ? KeeperColors.ink
                                  : KeeperColors.creamGold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (_banner != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _banner!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: KeeperColors.lampGold,
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _selected.isEmpty
                          ? null
                          : () => setState(() => _selected.clear()),
                      child: const Text('Deselect'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: KeeperColors.lampGold,
                        foregroundColor: KeeperColors.ink,
                      ),
                      onPressed: _selected.length == 3
                          ? () => _submit(complete)
                          : null,
                      child: Text('Submit (${_selected.length}/3)'),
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

/// 3. Hidden Treasure (Seek & Find) — Clean 6x6 word search on Armor of God.
class HiddenTreasureGame extends StatefulWidget {
  const HiddenTreasureGame({super.key, required this.game});
  final GameDefinition game;

  @override
  State<HiddenTreasureGame> createState() => _HiddenTreasureGameState();
}

class _HiddenTreasureGameState extends State<HiddenTreasureGame> {
  static const int _gridSize = 7;
  static const int _totalRounds = 10;
  static const List<({String theme, List<String> words})> _wordPacks = [
    (theme: 'Armor of God', words: ['TRUTH', 'FAITH', 'PEACE', 'SWORD', 'SHIELD']),
    (theme: 'Light & Grace', words: ['LIGHT', 'GRACE', 'MERCY', 'SAVED', 'CROSS']),
    (theme: 'Names of Jesus', words: ['JESUS', 'CHRIST', 'KING', 'BREAD', 'SHEPHERD']),
    (theme: 'Heroes of Faith', words: ['NOAH', 'DAVID', 'MOSES', 'ESTHER', 'DANIEL']),
    (theme: 'Fruit of Spirit', words: ['LOVE', 'PEACE', 'JOY', 'KIND', 'GOOD']),
    (theme: 'Prayer & Praise', words: ['PRAY', 'PSALM', 'GLORY', 'HONOR', 'AMEN']),
    (theme: 'Creation', words: ['EARTH', 'STARS', 'WATER', 'LIGHT', 'GARDEN']),
    (theme: 'Kingdom Heart', words: ['HEART', 'TRUST', 'STAND', 'HOPE', 'SPIRIT']),
    (theme: 'Gospel Road', words: ['GOSPEL', 'TRUTH', 'LIFE', 'WAY', 'CROWN']),
    (theme: 'Watchman', words: ['WATCH', 'GUARD', 'LAMP', 'EMBER', 'BRAVE']),
  ];

  final _rng = math.Random();
  int _round = 0;
  int _score = 0;
  late List<List<String>> _grid;
  late List<String> _targets;
  final List<(int, int)> _path = [];
  final Set<String> _found = {};
  final Set<(int, int)> _foundCells = {};

  @override
  void initState() {
    super.initState();
    _loadRound();
  }

  void _loadRound() {
    final pack = _wordPacks[_round % _wordPacks.length];
    final board = List.generate(_gridSize, (_) => List.filled(_gridSize, ''));
    final placed = <String>[];
    const dirs = [
      (0, 1),
      (1, 0),
      (1, 1),
      (-1, 1),
      (0, -1),
      (-1, 0),
      (1, -1),
    ];

    for (final raw in pack.words) {
      final word = raw.toUpperCase();
      if (word.length > _gridSize) continue;
      var ok = false;
      for (var attempt = 0; attempt < 90 && !ok; attempt++) {
        final d = dirs[_rng.nextInt(dirs.length)];
        final r0 = _rng.nextInt(_gridSize);
        final c0 = _rng.nextInt(_gridSize);
        final rEnd = r0 + d.$1 * (word.length - 1);
        final cEnd = c0 + d.$2 * (word.length - 1);
        if (rEnd < 0 || rEnd >= _gridSize || cEnd < 0 || cEnd >= _gridSize) {
          continue;
        }
        var fits = true;
        for (var i = 0; i < word.length; i++) {
          final cell = board[r0 + d.$1 * i][c0 + d.$2 * i];
          if (cell.isNotEmpty && cell != word[i]) {
            fits = false;
            break;
          }
        }
        if (fits) {
          for (var i = 0; i < word.length; i++) {
            board[r0 + d.$1 * i][c0 + d.$2 * i] = word[i];
          }
          placed.add(word);
          ok = true;
        }
      }
    }

    const alpha = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    for (var r = 0; r < _gridSize; r++) {
      for (var c = 0; c < _gridSize; c++) {
        if (board[r][c].isEmpty) {
          board[r][c] = alpha[_rng.nextInt(alpha.length)];
        }
      }
    }

    _grid = board;
    _targets = placed;
    _path.clear();
    _found.clear();
    _foundCells.clear();
  }

  String get _currentWord =>
      _path.map((p) => _grid[p.$1][p.$2]).join();

  void _tapCell(int r, int c, void Function(int) complete) {
    KeeperSfx.instance.tick();
    if (_path.contains((r, c))) return;
    if (_path.isNotEmpty) {
      final last = _path.last;
      if ((last.$1 - r).abs() > 1 || (last.$2 - c).abs() > 1) {
        setState(() => _path..clear()..add((r, c)));
        return;
      }
    }
    setState(() => _path.add((r, c)));
    final w = _currentWord;
    if (_targets.contains(w) && !_found.contains(w)) {
      KeeperSfx.instance.chime();
      setState(() {
        _found.add(w);
        _foundCells.addAll(_path);
        _path.clear();
        _score += 8;
      });
      if (_found.length == _targets.length) {
        Future<void>.delayed(const Duration(milliseconds: 550), () {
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
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pack = _wordPacks[_round % _wordPacks.length];
    return GameSessionHost(
      game: widget.game,
      verse: VerseBank.dailyVerse(),
      howToPlay:
          'Tap touching letters (horizontal, vertical, or diagonal) in the 7×7 grid to find all hidden words across 10 puzzles!',
      bodyBuilder: (context, complete) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: Column(
            children: [
              KeeperGameHud(
                roundLabel: 'Puzzle ${_round + 1}/$_totalRounds • ${_found.length}/${_targets.length}',
                extraBadge: pack.theme,
                progress: _targets.isEmpty ? 0 : _found.length / _targets.length,
                score: _score,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  for (final w in _targets)
                    Chip(
                      backgroundColor: _found.contains(w)
                          ? const Color(0xFF16A34A).withValues(alpha: 0.25)
                          : KeeperColors.nightBlue,
                      side: BorderSide(
                        color: _found.contains(w)
                            ? const Color(0xFF22C55E)
                            : KeeperColors.shieldTop,
                      ),
                      label: Text(
                        w,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          decoration: _found.contains(w)
                              ? TextDecoration.lineThrough
                              : null,
                          color: _found.contains(w)
                              ? const Color(0xFF4ADE80)
                              : KeeperColors.creamGold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: _gridSize,
                        mainAxisSpacing: 5,
                        crossAxisSpacing: 5,
                      ),
                      itemCount: _gridSize * _gridSize,
                      itemBuilder: (context, idx) {
                        final r = idx ~/ _gridSize;
                        final c = idx % _gridSize;
                        final inPath = _path.contains((r, c));
                        final isDone = _foundCells.contains((r, c));
                        return Material(
                          color: inPath
                              ? KeeperColors.lampGold
                              : (isDone
                                  ? const Color(0xFF16A34A)
                                      .withValues(alpha: 0.25)
                                  : KeeperColors.nightBlue),
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => _tapCell(r, c, complete),
                            child: Center(
                              child: Text(
                                _grid[r][c],
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                  color: inPath
                                      ? KeeperColors.ink
                                      : KeeperColors.creamGold,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _currentWord.isEmpty
                          ? 'Tap letters in order...'
                          : 'Spelling: $_currentWord',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: KeeperColors.lampGold,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed:
                        _path.isEmpty ? null : () => setState(() => _path.clear()),
                    child: const Text('Clear'),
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

/// 4. Cornerstone — Build Bible words using the blue center Cornerstone letter.
class CornerstoneGame extends StatefulWidget {
  const CornerstoneGame({super.key, required this.game});
  final GameDefinition game;

  @override
  State<CornerstoneGame> createState() => _CornerstoneGameState();
}

class _CornerstoneGameState extends State<CornerstoneGame> {
  static const List<({String center, List<String> outer, Set<String> words})> _boards = [
    (
      center: 'A',
      outer: ['F', 'I', 'T', 'H', 'S', 'P'],
      words: {'FAITH', 'PATH', 'PATHS', 'FAST', 'PAST', 'SAITH', 'HAST', 'PASS', 'STAFF', 'ACTS', 'HATH', 'ASH', 'SAT', 'HAT', 'TAP'},
    ),
    (
      center: 'R',
      outer: ['G', 'A', 'C', 'E', 'T', 'H'],
      words: {'GRACE', 'HEART', 'GREAT', 'EARTH', 'CHART', 'TRACE', 'CARE', 'HATE', 'RATE', 'TEAR', 'HEAR', 'RACE', 'CART', 'ART', 'EAR'},
    ),
    (
      center: 'T',
      outer: ['L', 'I', 'G', 'H', 'S', 'N'],
      words: {'LIGHT', 'SIGHT', 'NIGHT', 'THING', 'STING', 'SLING', 'LINT', 'HINT', 'SING', 'THIN', 'GIFT', 'LIST', 'TIN', 'SIT', 'HIT'},
    ),
    (
      center: 'O',
      outer: ['S', 'W', 'R', 'D', 'M', 'A'],
      words: {'SWORD', 'ARMOR', 'WORDS', 'ROADS', 'DARTS', 'SMART', 'WARM', 'ROAD', 'ROAR', 'SOAR', 'WORM', 'MOOR', 'OAR', 'ROW'},
    ),
    (
      center: 'E',
      outer: ['P', 'A', 'C', 'S', 'R', 'V'],
      words: {'PEACE', 'SERVE', 'VERSE', 'SPEAR', 'SPARE', 'CARE', 'PACE', 'SAVE', 'CAVE', 'RACE', 'EARS', 'PEAR', 'SEA', 'EAR', 'ARE'},
    ),
  ];

  late final ({String center, List<String> outer, Set<String> words}) _board =
      _boards[math.Random().nextInt(_boards.length)];
  String get _center => _board.center;
  List<String> get _outer => _board.outer;
  Set<String> get _validWords => _board.words;
  late final List<String> _outerShuffled = List.of(_outer);

  void _shuffleOuter() {
    KeeperSfx.instance.tick();
    setState(() => _outerShuffled.shuffle(math.Random()));
  }

  List<String> get _placeWords => _validWords
      .where((w) => const {'PATH', 'PATHS', 'EARTH', 'ROADS', 'ROAD', 'SEA', 'CAVE'}.contains(w))
      .toList();
  List<String> get _bibleWords =>
      _validWords.where((w) => !_placeWords.contains(w)).toList();

  bool _started = false;
  String _difficulty = 'Medium';
  String _draft = '';
  final Set<String> _found = {};
  String? _status;
  int _elapsedSec = 0;
  Timer? _timer;

  int get _goal => switch (_difficulty) {
        'Easy' => 4,
        'Hard' => 7,
        _ => 5,
      };

  void _startClock() {
    KeeperSfx.instance.chime();
    setState(() => _started = true);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSec++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _submit(void Function(int) complete) {
    final w = _draft.trim().toUpperCase();
    if (w.length < 3) {
      KeeperSfx.instance.shatter();
      setState(() => _status = 'Use at least 3 letters.');
      return;
    }
    if (!w.contains(_center)) {
      KeeperSfx.instance.shatter();
      setState(() => _status = 'Every word must use the center $_center!');
      return;
    }
    if (_validWords.contains(w) && !_found.contains(w)) {
      KeeperSfx.instance.chime();
      setState(() {
        _found.add(w);
        _draft = '';
        _status = '+${w.length * 4} pts — "$w"!';
      });
      if (_found.length >= _goal) {
        _timer?.cancel();
        Future<void>.delayed(const Duration(milliseconds: 600), () {
          if (mounted) complete(35 + _found.length * 4);
        });
      }
    } else {
      KeeperSfx.instance.shatter();
      setState(() {
        _draft = '';
        _status = _found.contains(w) ? 'Already found!' : 'Try another word.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mm = (_elapsedSec ~/ 60).toString();
    final ss = (_elapsedSec % 60).toString().padLeft(2, '0');

    return GameSessionHost(
      game: widget.game,
      verse: VerseBank.dailyVerse(),
      howToPlay:
          'Make Bible words from the 7 letters. Every word must contain the blue center Cornerstone letter ($_center), and letters can repeat.',
      bodyBuilder: (context, complete) {
        if (!_started) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: KeeperColors.lampGold,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'WEEKLY PUZZLE',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 11,
                      color: KeeperColors.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'Easy', label: Text('Easy')),
                    ButtonSegment(value: 'Medium', label: Text('Medium')),
                    ButtonSegment(value: 'Hard', label: Text('Hard')),
                  ],
                  selected: {_difficulty},
                  onSelectionChanged: (s) =>
                      setState(() => _difficulty = s.first),
                ),
                const SizedBox(height: 20),
                const Text(
                  '0:00',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: KeeperColors.creamGold,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Find $_goal Bible words from these letters. Every answer has the blue center letter ($_center), and letters can repeat.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.45,
                    color: KeeperColors.mist,
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: KeeperColors.lampGold,
                    foregroundColor: KeeperColors.ink,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 16,
                    ),
                  ),
                  onPressed: _startClock,
                  child: const Text(
                    'Start the clock',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                  ),
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: Column(
            children: [
              KeeperGameHud(
                roundLabel: '${_found.length} / $_goal Words',
                progress: _found.length / _goal,
                timerText: '$mm:$ss',
              ),
              const SizedBox(height: 12),
              if (_found.isNotEmpty)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final w in _found)
                      Chip(
                        backgroundColor: KeeperColors.nightBlue,
                        label: Text(
                          w,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: KeeperColors.lampGold,
                          ),
                        ),
                      ),
                  ],
                ),
              const Spacer(),
              Text(
                _draft.isEmpty ? 'TAP LETTERS' : _draft,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                  color: KeeperColors.creamGold,
                ),
              ),
              if (_status != null) ...[
                const SizedBox(height: 6),
                Text(
                  _status!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: KeeperColors.lampGold,
                  ),
                ),
              ],
              const Spacer(),
              SizedBox(
                width: 210,
                height: 196,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    _LetterHex(
                      letter: _center,
                      isCenter: true,
                      onTap: () {
                        KeeperSfx.instance.tick();
                        setState(() => _draft += _center);
                      },
                    ),
                    for (var i = 0; i < 6; i++)
                      Transform.translate(
                        offset: Offset(
                          68 * math.cos(i * math.pi / 3 - math.pi / 6),
                          68 * math.sin(i * math.pi / 3 - math.pi / 6),
                        ),
                        child: _LetterHex(
                          letter: _outerShuffled[i],
                          isCenter: false,
                          onTap: () {
                            KeeperSfx.instance.tick();
                            setState(() => _draft += _outerShuffled[i]);
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _draft.isEmpty
                          ? null
                          : () {
                              KeeperSfx.instance.tick(0.8);
                              setState(
                                () => _draft =
                                    _draft.substring(0, _draft.length - 1),
                              );
                            },
                      child: const Text('Delete'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _shuffleOuter,
                      child: const Text('Shuffle'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: KeeperColors.lampGold,
                        foregroundColor: KeeperColors.ink,
                      ),
                      onPressed: () => _submit(complete),
                      child: const Text('Enter'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: KeeperColors.nightBlue.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: KeeperColors.shieldTop.withValues(alpha: 0.6),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_placeWords.isNotEmpty) ...[
                          Text(
                            'PLACES • ${_placeWords.where(_found.contains).length} OF ${_placeWords.length}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              color: KeeperColors.mist,
                            ),
                          ),
                          const SizedBox(height: 6),
                          _CornerstoneSlotWrap(
                              words: _placeWords, found: _found),
                          const SizedBox(height: 10),
                        ],
                        Text(
                          'BIBLE WORDS • ${_bibleWords.where(_found.contains).length} OF ${_bibleWords.length}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                            color: KeeperColors.mist,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _CornerstoneSlotWrap(words: _bibleWords, found: _found),
                      ],
                    ),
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

class _LetterHex extends StatelessWidget {
  const _LetterHex({
    required this.letter,
    required this.isCenter,
    required this.onTap,
  });

  final String letter;
  final bool isCenter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isCenter ? const Color(0xFF2563EB) : KeeperColors.nightBlue,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 60,
          height: 60,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isCenter
                  ? const Color(0xFF60A5FA)
                  : KeeperColors.shieldTop,
              width: 1.5,
            ),
          ),
          child: Text(
            letter,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: KeeperColors.creamGold,
            ),
          ),
        ),
      ),
    );
  }
}

class _CornerstoneSlotWrap extends StatelessWidget {
  const _CornerstoneSlotWrap({required this.words, required this.found});
  final List<String> words;
  final Set<String> found;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: words.map((w) {
        final isFound = found.contains(w);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: isFound
                ? const Color(0xFF2563EB).withValues(alpha: 0.35)
                : KeeperColors.midnight.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isFound
                  ? const Color(0xFF60A5FA)
                  : KeeperColors.mist.withValues(alpha: 0.3),
            ),
          ),
          child: Text(
            isFound ? w : List.filled(w.length, '_').join(' '),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: isFound ? KeeperColors.creamGold : KeeperColors.mist,
            ),
          ),
        );
      }).toList(),
    );
  }
}
