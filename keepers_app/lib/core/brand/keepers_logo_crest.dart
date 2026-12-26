import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/keeper_colors.dart';

/// Maps v in [a, b] to 0..1, clamped.
double seg(double v, double a, double b) =>
    ((v - a) / (b - a)).clamp(0.0, 1.0).toDouble();

double ease(Curve c, double v, double a, double b) => c.transform(seg(v, a, b));

Path sparklePath(double cx, double cy, double r) {
  final k = r * 0.28;
  return Path()
    ..moveTo(cx, cy - r)
    ..lineTo(cx + k, cy - k)
    ..lineTo(cx + r, cy)
    ..lineTo(cx + k, cy + k)
    ..lineTo(cx, cy + r)
    ..lineTo(cx - k, cy + k)
    ..lineTo(cx - r, cy)
    ..lineTo(cx - k, cy - k)
    ..close();
}

/// Animated Keepers of the Kingdom crest built from `assets/brand/app_icon_1024.png`
/// with rotating sunburst rays, fire/ice dual aura, shockwave ring, and optional title lockup.
class KeepersLogoCrest extends StatelessWidget {
  const KeepersLogoCrest({
    super.key,
    required this.progress,
    this.size = 280,
    this.showTitle = true,
  });

  /// Overall animation progress 0..1 (at 1.0 the crest is fully revealed).
  final double progress;
  final double size;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final reveal = ease(Curves.easeOutBack, progress, 0.08, 0.72);
    final opacity = seg(progress, 0.05, 0.35);
    final stampPulse =
        1.0 + 0.045 * math.sin(math.pi * seg(progress, 0.80, 0.94));
    final titleAlpha = ease(Curves.easeOut, progress, 0.55, 0.90);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size * 1.18,
          height: size * 1.18,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(size * 1.18),
                painter: _CrestAuraPainter(progress: progress),
              ),
              Opacity(
                opacity: opacity,
                child: Transform.scale(
                  scale: (0.72 + 0.28 * reveal) * stampPulse,
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: KeeperColors.lampGold,
                        width: 3.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: KeeperColors.lampGold.withValues(alpha: 0.32),
                          blurRadius: 28,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/brand/app_icon_1024.png',
                            fit: BoxFit.cover,
                          ),
                          CustomPaint(
                            painter: _CrestShinePainter(progress: progress),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showTitle) ...[
          const SizedBox(height: 10),
          Opacity(
            opacity: titleAlpha,
            child: Column(
              children: [
                Text(
                  'KEEPERS OF THE KINGDOM',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: KeeperColors.creamGold,
                    fontSize: (size * 0.082).clamp(16.0, 24.0),
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.8,
                    shadows: const [
                      Shadow(
                        color: KeeperColors.outline,
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'GROWING AS A FOLLOWER',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: KeeperColors.mist,
                    fontSize: (size * 0.044).clamp(10.5, 13.5),
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CrestAuraPainter extends CustomPainter {
  const _CrestAuraPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final maxR = size.width * 0.5;

    // Fire (left) & Ice (right) dual sword glow behind the crest.
    final auraAlpha = ease(Curves.easeOutCubic, progress, 0.1, 0.5);
    if (auraAlpha > 0) {
      canvas.drawCircle(
        c + Offset(-maxR * 0.34, 0),
        maxR * 0.55,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFF7B1C).withValues(alpha: 0.32 * auraAlpha),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: c + Offset(-maxR * 0.34, 0),
              radius: maxR * 0.55,
            ),
          ),
      );
      canvas.drawCircle(
        c + Offset(maxR * 0.34, 0),
        maxR * 0.55,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFF4CC9FF).withValues(alpha: 0.30 * auraAlpha),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: c + Offset(maxR * 0.34, 0),
              radius: maxR * 0.55,
            ),
          ),
      );
    }

    // Rotating golden sunburst rays.
    final rayAlpha = ease(Curves.easeOutCubic, progress, 0.05, 0.4) * 0.22;
    if (rayAlpha > 0) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(progress * 0.45);
      const count = 16;
      for (var i = 0; i < count; i++) {
        final a0 = 2 * math.pi * i / count;
        final a1 = a0 + math.pi / count * 0.7;
        canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..lineTo(maxR * math.cos(a0), maxR * math.sin(a0))
            ..lineTo(maxR * math.cos(a1), maxR * math.sin(a1))
            ..close(),
          Paint()
            ..shader = RadialGradient(
              colors: [
                KeeperColors.lampGold.withValues(alpha: rayAlpha),
                Colors.transparent,
              ],
            ).createShader(Rect.fromCircle(center: Offset.zero, radius: maxR)),
        );
      }
      canvas.restore();
    }

    // Expanding shockwave ring on stamp.
    final sh = ease(Curves.easeOut, progress, 0.80, 1.0);
    if (sh > 0 && sh < 1) {
      canvas.drawCircle(
        c,
        maxR * (0.72 + 0.26 * sh),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 + 5 * (1 - sh)
          ..color = KeeperColors.lampGold.withValues(alpha: 0.65 * (1 - sh)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CrestAuraPainter old) =>
      old.progress != progress;
}

class _CrestShinePainter extends CustomPainter {
  const _CrestShinePainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = ease(Curves.easeInOut, progress, 0.75, 1.0);
    if (sx <= 0 || sx >= 1) return;
    canvas.save();
    canvas.skew(-0.32, 0);
    final x = -size.width * 0.4 + sx * size.width * 1.8;
    final rect = Rect.fromLTWH(x, 0, size.width * 0.22, size.height);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: 0.35),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CrestShinePainter old) =>
      old.progress != progress;
}

/// Rising embers across the whole screen (reused across splash and cinematic).
class EmberPainter extends CustomPainter {
  const EmberPainter(this.t, {this.count = 28});
  final double t;
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(7);
    for (var i = 0; i < count; i++) {
      final x0 = rnd.nextDouble();
      final speed = 0.25 + rnd.nextDouble() * 0.5;
      final phase = rnd.nextDouble();
      final r = 1.2 + rnd.nextDouble() * 2.4;
      final life = (phase + t * speed * 3) % 1.0;
      final x = size.width * (x0 + math.sin(life * 6 + i) * 0.03);
      final y = size.height * (1.05 - life * 1.1);
      final a = (math.sin(life * math.pi) * 0.8).clamp(0.0, 1.0).toDouble();
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()
          ..color = (i.isEven ? KeeperColors.lampGold : KeeperColors.ember)
              .withValues(alpha: a),
      );
    }
  }

  @override
  bool shouldRepaint(covariant EmberPainter old) =>
      old.t != t || old.count != count;
}
