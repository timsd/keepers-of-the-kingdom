import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/keeper_colors.dart';

/// Studio 2D Hero Showcase combining the sunlit Kingdom Citadel backdrop,
/// breathing/floating 2D Knight portrait, orbiting golden ember particles,
/// and a dynamic Armor aura that intensifies as the player forges all 6 pieces.
class AnimatedKnightHeroBanner extends StatefulWidget {
  const AnimatedKnightHeroBanner({
    super.key,
    required this.rankTitle,
    required this.forgedCount,
    required this.totalArmor,
    required this.embers,
    required this.lampStreak,
    this.compact = false,
  });

  final String rankTitle;
  final int forgedCount;
  final int totalArmor;
  final int embers;
  final int lampStreak;
  final bool compact;

  @override
  State<AnimatedKnightHeroBanner> createState() =>
      _AnimatedKnightHeroBannerState();
}

class _AnimatedKnightHeroBannerState extends State<AnimatedKnightHeroBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  )..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final armorRatio =
        (widget.forgedCount / math.max(1, widget.totalArmor)).clamp(0.0, 1.0);
    final height = widget.compact ? 148.0 : 196.0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Painterly Kingdom Citadel backdrop
            Image.asset(
              'assets/art/castle_kingdom_bg.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
            // 2. Dark cinematic readability vignette
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    KeeperColors.deepSky.withValues(alpha: 0.90),
                    KeeperColors.deepSky.withValues(alpha: 0.55),
                    KeeperColors.deepSky.withValues(alpha: 0.28),
                  ],
                ),
              ),
            ),
            // 3. Floating golden ember particles
            AnimatedBuilder(
              animation: _anim,
              builder: (_, _) => CustomPaint(
                painter: _EmberParticlesPainter(
                  phase: _anim.value,
                  intensity: 0.45 + armorRatio * 0.55,
                ),
              ),
            ),
            // 4. Foreground layout: Rank/Status on left + breathing 2D Knight on right
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: KeeperColors.lampGold.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color:
                                  KeeperColors.lampGold.withValues(alpha: 0.65),
                            ),
                          ),
                          child: Text(
                            widget.rankTitle.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: KeeperColors.lampGold,
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.compact
                              ? 'Knight Armory'
                              : 'Keeper of the Kingdom',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          children: [
                            _StatPill(
                              icon: Icons.shield_rounded,
                              label:
                                  '${widget.forgedCount}/${widget.totalArmor} Armor',
                              color: KeeperColors.lampGold,
                            ),
                            _StatPill(
                              icon: Icons.local_fire_department_rounded,
                              label: '${widget.lampStreak}d',
                              color: KeeperColors.ember,
                            ),
                            _StatPill(
                              icon: Icons.bolt_rounded,
                              label: '${widget.embers}',
                              color: KeeperColors.truthGreen,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Breathing / floating 2D Knight Hero portrait with glowing armor rim
                  AnimatedBuilder(
                    animation: _anim,
                    builder: (_, child) {
                      final bob = math.sin(_anim.value * math.pi * 2) * 4.5;
                      final glow =
                          0.35 + (math.sin(_anim.value * math.pi * 2) + 1) * 0.22;
                      return Transform.translate(
                        offset: Offset(0, bob),
                        child: Container(
                          width: widget.compact ? 104 : 128,
                          height: widget.compact ? 116 : 156,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: KeeperColors.lampGold.withValues(
                                alpha: 0.55 + armorRatio * 0.45,
                              ),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: KeeperColors.lampGold.withValues(
                                  alpha: glow * (0.4 + armorRatio * 0.6),
                                ),
                                blurRadius: 18,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: child,
                          ),
                        ),
                      );
                    },
                    child: Image.asset(
                      'assets/art/knight_keeper_hero.jpg',
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _EmberParticlesPainter extends CustomPainter {
  const _EmberParticlesPainter({
    required this.phase,
    required this.intensity,
  });

  final double phase;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 16; i++) {
      final seed = (i * 37.3) % 1.0;
      final x = ((seed + phase * (0.08 + (i % 3) * 0.03)) % 1.0) * size.width;
      final y =
          (1.0 - ((phase * (0.35 + (i % 4) * 0.12) + i * 0.17) % 1.0)) *
              size.height;
      final alpha = (math.sin(phase * math.pi * 2 + i) * 0.35 + 0.55) *
          intensity *
          0.75;
      paint.color = (i.isEven ? KeeperColors.lampGold : KeeperColors.ember)
          .withValues(alpha: alpha.clamp(0.05, 0.85));
      canvas.drawCircle(Offset(x, y), 1.4 + (i % 3) * 0.8, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _EmberParticlesPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.intensity != intensity;
}

/// Reusable studio 2D Battle Arena backdrop with subtle golden embers and
/// reactive hit-flash + screen-shake feel for arcade trials.
class StudioBattleArenaBackdrop extends StatelessWidget {
  const StudioBattleArenaBackdrop({
    super.key,
    required this.flashColor,
    required this.flashProgress,
    required this.child,
  });

  final Color? flashColor;
  final double flashProgress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final shake = flashColor != null && flashProgress < 0.65
        ? math.sin(flashProgress * math.pi * 8) * (1.0 - flashProgress) * 6.0
        : 0.0;

    return Transform.translate(
      offset: Offset(shake, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/art/battle_arena_bg.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.bottomCenter,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: KeeperColors.deepSky.withValues(alpha: 0.32),
              ),
            ),
            child,
            if (flashColor != null && flashProgress < 0.85) ...[
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: flashColor!.withValues(
                      alpha: ((1.0 - flashProgress) * 0.24).clamp(0.0, 0.24),
                    ),
                  ),
                ),
              ),
              IgnorePointer(
                child: CustomPaint(
                  painter: _HitSparkBurstPainter(
                    progress: flashProgress,
                    color: flashColor!,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HitSparkBurstPainter extends CustomPainter {
  const _HitSparkBurstPainter({
    required this.progress,
    required this.color,
  });

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.36);
    final maxR = math.min(size.width, size.height) * 0.38;
    final fade = (1.0 - progress).clamp(0.0, 1.0);
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = color.withValues(alpha: (fade * 0.9).clamp(0.0, 0.9));

    for (int i = 0; i < 14; i++) {
      final angle = (i / 14) * math.pi * 2;
      final dist = maxR * (0.15 + progress * 0.85) * (0.75 + (i % 3) * 0.14);
      final pos = Offset(
        center.dx + math.cos(angle) * dist,
        center.dy + math.sin(angle) * dist,
      );
      canvas.drawCircle(pos, (3.6 * fade + 1.2), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _HitSparkBurstPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
