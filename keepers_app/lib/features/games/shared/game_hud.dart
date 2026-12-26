import 'package:flutter/material.dart';
import '../../../core/theme/keeper_colors.dart';

/// Compact, uncluttered top HUD bar shared across Keepers trials.
class KeeperGameHud extends StatelessWidget {
  const KeeperGameHud({
    super.key,
    required this.roundLabel,
    this.progress,
    this.streak,
    this.score,
    this.timerText,
    this.extraBadge,
  });

  final String roundLabel;
  final double? progress;
  final int? streak;
  final int? score;
  final String? timerText;
  final String? extraBadge;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            _HudPill(
              text: roundLabel,
              color: KeeperColors.creamGold,
              bg: KeeperColors.nightBlue,
            ),
            if (extraBadge != null) ...[
              const SizedBox(width: 8),
              _HudPill(
                text: extraBadge!,
                color: KeeperColors.lampGold,
                bg: KeeperColors.nightBlue,
              ),
            ],
            const Spacer(),
            if (timerText != null) ...[
              _HudPill(
                icon: Icons.timer_outlined,
                text: timerText!,
                color: KeeperColors.creamGold,
                bg: KeeperColors.nightBlue,
              ),
              const SizedBox(width: 8),
            ],
            if (streak != null) ...[
              _HudPill(
                icon: Icons.local_fire_department_rounded,
                text: '$streak',
                color: KeeperColors.lampGold,
                bg: KeeperColors.lampGold.withValues(alpha: 0.14),
                borderColor: KeeperColors.lampGold.withValues(alpha: 0.45),
              ),
              const SizedBox(width: 8),
            ],
            if (score != null)
              _HudPill(
                icon: Icons.star_rounded,
                text: '$score',
                color: KeeperColors.ember,
                bg: KeeperColors.nightBlue,
              ),
          ],
        ),
        if (progress != null) ...[
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress!.clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: KeeperColors.nightBlue,
              valueColor: const AlwaysStoppedAnimation<Color>(
                KeeperColors.lampGold,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _HudPill extends StatelessWidget {
  const _HudPill({
    this.icon,
    required this.text,
    required this.color,
    required this.bg,
    this.borderColor,
  });

  final IconData? icon;
  final String text;
  final Color color;
  final Color bg;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: borderColor ?? KeeperColors.shieldTop,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

enum KeeperKeyState { unused, exact, present, absent }

/// Full-width on-screen QWERTY keyboard modeled after MemoryVerses mobile UI.
class KeeperKeyboard extends StatelessWidget {
  const KeeperKeyboard({
    super.key,
    required this.onLetter,
    this.onBackspace,
    this.onEnter,
    this.keyStates = const {},
    this.showEnter = false,
  });

  final ValueChanged<String> onLetter;
  final VoidCallback? onBackspace;
  final VoidCallback? onEnter;
  final Map<String, KeeperKeyState> keyStates;
  final bool showEnter;

  static const _rows = [
    ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
    ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'],
    ['Z', 'X', 'C', 'V', 'B', 'N', 'M'],
  ];

  Color _bgFor(KeeperKeyState st) => switch (st) {
        KeeperKeyState.exact => const Color(0xFF16A34A),
        KeeperKeyState.present => KeeperColors.lampGold,
        KeeperKeyState.absent => KeeperColors.midnight,
        KeeperKeyState.unused => KeeperColors.nightBlue,
      };

  Color _fgFor(KeeperKeyState st) => switch (st) {
        KeeperKeyState.present => KeeperColors.ink,
        KeeperKeyState.absent => KeeperColors.mist,
        _ => KeeperColors.creamGold,
      };

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < _rows.length; r++) ...[
          if (r > 0) const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (r == 2 && showEnter && onEnter != null)
                _ActionKey(
                  label: 'GO',
                  onTap: onEnter!,
                  bg: KeeperColors.lampGold,
                  fg: KeeperColors.ink,
                ),
              for (final ch in _rows[r])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2.2),
                    child: Material(
                      color: _bgFor(keyStates[ch] ?? KeeperKeyState.unused),
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => onLetter(ch),
                        child: Container(
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: KeeperColors.shieldTop,
                              width: 0.7,
                            ),
                          ),
                          child: Text(
                            ch,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: _fgFor(
                                keyStates[ch] ?? KeeperKeyState.unused,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (r == 2 && onBackspace != null)
                _ActionKey(
                  icon: Icons.backspace_outlined,
                  onTap: onBackspace!,
                  bg: KeeperColors.nightBlue,
                  fg: KeeperColors.creamGold,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ActionKey extends StatelessWidget {
  const _ActionKey({
    this.label,
    this.icon,
    required this.onTap,
    required this.bg,
    required this.fg,
  });

  final String? label;
  final IconData? icon;
  final VoidCallback onTap;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.5),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: KeeperColors.shieldTop, width: 0.7),
            ),
            child: icon != null
                ? Icon(icon, size: 18, color: fg)
                : Text(
                    label ?? '',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      color: fg,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
