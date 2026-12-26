import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../../core/brand/keepers_logo_crest.dart';
import '../../../core/theme/keeper_colors.dart';
import '../../../data/models/armor_piece.dart';
import '../../../data/models/game_definition.dart';
import '../../../data/models/lie_truth_pair.dart';
import '../intro_timeline.dart';
import '../keeper_figure.dart';

/// Real-time 60-120fps master CustomPainter for all 8 entrance cinematic scenes.
/// Visuals are a pure function of [t] (seconds, 0..28).
class EntranceCinematicPainter extends CustomPainter {
  EntranceCinematicPainter({
    required this.t,
    required this.reduceFlashing,
    required this.forgedArmor,
    required this.lieTruthTrio,
  });

  final double t;
  final bool reduceFlashing;
  final Set<ArmorPieceId> forgedArmor;
  final List<LieTruthPair> lieTruthTrio;

  // Cached static layers (ui.Picture) keyed by canvas size.
  static ui.Picture? _mountainPicture;
  static Size? _mountainSize;
  static ui.Picture? _rockPicture;
  static Size? _rockSize;

  @override
  void paint(Canvas canvas, Size size) {
    final scene = IntroTimeline.sceneIndexAt(t);

    // Micro screen-shake on major impacts (disabled in reduceFlashing mode).
    Offset shake = Offset.zero;
    if (!reduceFlashing) {
      shake += _impactShake(t, IntroTimeline.titleSlamSec, 9.0, 0.35);
      for (final hit in IntroTimeline.shieldImpactTimes) {
        shake += _impactShake(t, hit, 4.5, 0.22);
      }
    }

    canvas.save();
    canvas.translate(shake.dx, shake.dy);

    switch (scene) {
      case 0:
        _paintStaticScene(canvas, size);
      case 1:
        _paintDawnScene(canvas, size, dawnProgress: seg(t, 3.0, 6.0));
      case 2:
        _paintLiesVsTruthScene(canvas, size);
      case 3:
        _paintArmorScene(canvas, size);
      case 4:
        _paintPortalsScene(canvas, size);
      case 5:
        _paintStandScene(canvas, size);
      default:
        _paintTitleAndIdleScene(canvas, size);
    }

    // Scene transition flashes (softened & clamped in reduceFlashing mode).
    _paintTransitionFlashes(canvas, size);

    canvas.restore();
  }

  Offset _impactShake(
    double now,
    double impactSec,
    double amplitude,
    double duration,
  ) {
    final dt = now - impactSec;
    if (dt < 0 || dt > duration) return Offset.zero;
    final decay = 1.0 - (dt / duration);
    return Offset(
      math.sin(dt * 95) * amplitude * decay,
      math.cos(dt * 115) * amplitude * decay,
    );
  }

  void _paintTransitionFlashes(Canvas canvas, Size size) {
    double flashAlpha = 0.0;
    // Gate flash around 17.6s -> 18.2s
    if (t >= 17.5 && t <= 18.25) {
      final p = seg(t, 17.5, 18.25);
      flashAlpha = math.sin(p * math.pi) * 0.72;
    }
    // Title slam flash around 23.85s -> 24.55s
    if (t >= 23.85 && t <= 24.55) {
      final p = seg(t, 23.85, 24.55);
      flashAlpha = math.max(flashAlpha, math.sin(p * math.pi) * 0.85);
    }

    if (flashAlpha <= 0) return;
    if (reduceFlashing) {
      flashAlpha = math.min(flashAlpha, 0.35);
    }
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, 0.1),
          radius: 1.1,
          colors: [
            Colors.white.withValues(alpha: flashAlpha),
            KeeperColors.creamGold.withValues(alpha: flashAlpha * 0.8),
            KeeperColors.lampGold.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );
  }

  // ---------------------------------------------------------------------------
  // SCENE 1 (0-3s): THE STATIC
  // ---------------------------------------------------------------------------
  void _paintStaticScene(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = KeeperColors.deepSky,
    );

    // Low-contrast static noise capped at <= 8 Hz (frozen in reduceFlashing).
    final step = reduceFlashing ? 0 : (t * 8).floor();
    final rnd = math.Random(101 + step);
    final bandPaint = Paint()..color = KeeperColors.mist.withValues(alpha: 0.07);
    for (var i = 0; i < 42; i++) {
      final y = rnd.nextDouble() * size.height;
      final h = 1.5 + rnd.nextDouble() * 3.0;
      final w = size.width * (0.25 + rnd.nextDouble() * 0.75);
      final x = rnd.nextDouble() * (size.width - w);
      canvas.drawRect(Rect.fromLTWH(x, y, w, h), bandPaint);
    }

    // Golden light crack widening from center.
    final crack = ease(Curves.easeInOutCubic, t, 0.35, 3.0);
    final cx = size.width / 2;
    final cy = size.height * 0.5;
    final halfH = size.height * 0.45 * crack;
    final halfW = 2.0 + math.pow(crack, 3) * (size.width * 0.42);

    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: halfW * 2.4, height: halfH * 2.1),
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26)
        ..color = KeeperColors.lampGold.withValues(alpha: 0.38 * crack),
    );

    final rift = Path()
      ..moveTo(cx, cy - halfH)
      ..quadraticBezierTo(cx + halfW * 0.65, cy, cx, cy + halfH)
      ..quadraticBezierTo(cx - halfW * 0.65, cy, cx, cy - halfH)
      ..close();
    canvas.drawPath(
      rift,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            KeeperColors.lampGold,
            Colors.white,
            KeeperColors.creamGold,
          ],
        ).createShader(Rect.fromCenter(
          center: Offset(cx, cy),
          width: halfW * 2,
          height: halfH * 2,
        )),
    );
  }

  // ---------------------------------------------------------------------------
  // SCENE 2 (3-6s): LIGHT BREAKS
  // ---------------------------------------------------------------------------
  void _paintDawnScene(
    Canvas canvas,
    Size size, {
    required double dawnProgress,
    double darknessOverlay = 0.0,
  }) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(KeeperColors.deepSky, KeeperColors.midnight, dawnProgress)!,
            Color.lerp(KeeperColors.midnight, KeeperColors.shieldTop, dawnProgress)!,
            Color.lerp(KeeperColors.nightBlue, KeeperColors.ember, dawnProgress * 0.55)!,
          ],
          stops: const [0.0, 0.62, 1.0],
        ).createShader(rect),
    );

    // Volumetric rotating sunburst rays.
    final sunCenter = Offset(size.width * 0.5, size.height * 0.66);
    final rayAlpha = (0.28 * (1 - darknessOverlay * 0.7)).clamp(0.0, 1.0);
    canvas.save();
    canvas.translate(sunCenter.dx, sunCenter.dy);
    canvas.rotate(t * 0.14);
    const rayCount = 16;
    for (var i = 0; i < rayCount; i++) {
      final a0 = 2 * math.pi * i / rayCount;
      final a1 = a0 + math.pi / rayCount * 0.7;
      final r = size.height * 0.9;
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(r * math.cos(a0), r * math.sin(a0))
          ..lineTo(r * math.cos(a1), r * math.sin(a1))
          ..close(),
        Paint()
          ..shader = RadialGradient(
            colors: [
              KeeperColors.creamGold.withValues(alpha: rayAlpha),
              KeeperColors.lampGold.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
      );
    }
    canvas.restore();

    // Horizon sun glow.
    canvas.drawCircle(
      sunCenter,
      size.width * 0.42,
      Paint()
        ..shader = RadialGradient(
          colors: [
            KeeperColors.creamGold.withValues(alpha: 0.65 * (1 - darknessOverlay * 0.7)),
            KeeperColors.ember.withValues(alpha: 0.25 * (1 - darknessOverlay * 0.7)),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: size.width * 0.42)),
    );

    // Cached parallax mountain range.
    _drawCachedMountains(canvas, size);

    if (darknessOverlay > 0) {
      canvas.drawRect(
        rect,
        Paint()..color = KeeperColors.deepSky.withValues(alpha: darknessOverlay),
      );
    }

    // Rising embers.
    EmberPainter(t * 0.08, count: reduceFlashing ? 12 : 34).paint(canvas, size);
  }

  void _drawCachedMountains(Canvas canvas, Size size) {
    if (_mountainPicture == null || _mountainSize != size) {
      final recorder = ui.PictureRecorder();
      final c = Canvas(recorder, Offset.zero & size);
      final w = size.width;
      final h = size.height;

      final far = Path()
        ..moveTo(0, h)
        ..lineTo(0, h * 0.66)
        ..lineTo(w * 0.22, h * 0.56)
        ..lineTo(w * 0.46, h * 0.64)
        ..lineTo(w * 0.72, h * 0.53)
        ..lineTo(w, h * 0.63)
        ..lineTo(w, h)
        ..close();
      c.drawPath(far, Paint()..color = const Color(0xFF102044));

      final near = Path()
        ..moveTo(0, h)
        ..lineTo(0, h * 0.75)
        ..lineTo(w * 0.18, h * 0.68)
        ..lineTo(w * 0.50, h * 0.76)
        ..lineTo(w * 0.80, h * 0.67)
        ..lineTo(w, h * 0.74)
        ..lineTo(w, h)
        ..close();
      c.drawPath(near, Paint()..color = KeeperColors.midnight);

      _mountainPicture = recorder.endRecording();
      _mountainSize = size;
    }
    canvas.drawPicture(_mountainPicture!);
  }

  // ---------------------------------------------------------------------------
  // SCENE 3 (6-12s): LIES VS TRUTH (Flaming arrows + glass-shatter bursts)
  // ---------------------------------------------------------------------------
  void _paintLiesVsTruthScene(Canvas canvas, Size size) {
    _paintDawnScene(canvas, size, dawnProgress: 1.0, darknessOverlay: 0.62);

    final cardW = math.min(size.width * 0.82, 360.0);
    final cardH = 88.0;
    final startY = size.height * 0.23;
    final gap = cardH + 22.0;

    for (var i = 0; i < 3; i++) {
      final pair = lieTruthTrio[i % lieTruthTrio.length];
      final shatterAt = IntroTimeline.lieShatterTimes[i];
      final appearP = ease(Curves.easeOutCubic, t, 6.1 + i * 0.35, 6.55 + i * 0.35);
      if (appearP <= 0) continue;

      final cy = startY + i * gap;
      final rect = Rect.fromCenter(
        center: Offset(size.width / 2, cy),
        width: cardW,
        height: cardH,
      );

      final isShattered = t >= shatterAt;
      final shatterDt = t - shatterAt;

      // Incoming golden/flaming arrow right before shatterAt.
      if (t >= shatterAt - 0.45 && t < shatterAt + 0.08) {
        final ap = seg(t, shatterAt - 0.45, shatterAt);
        final from = Offset(i.isEven ? -40 : size.width + 40, cy - 90);
        final to = rect.center;
        final pos = Offset.lerp(from, to, ap)!;
        _drawFlamingArrow(canvas, from, pos, to);
      }

      if (!isShattered) {
        // Lie card (dark thorn-tinted card).
        canvas.save();
        canvas.translate(rect.center.dx, rect.center.dy);
        canvas.scale(0.88 + 0.12 * appearP);
        canvas.translate(-rect.center.dx, -rect.center.dy);

        final rr = RRect.fromRectAndRadius(rect, const Radius.circular(16));
        canvas.drawRRect(
          rr,
          Paint()..color = const Color(0xFF1A1426).withValues(alpha: 0.92 * appearP),
        );
        canvas.drawRRect(
          rr,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = KeeperColors.thornRed.withValues(alpha: 0.7 * appearP),
        );
        _drawCenteredText(
          canvas,
          text: '"${pair.lie}"',
          center: rect.center,
          maxWidth: cardW - 32,
          style: TextStyle(
            color: KeeperColors.mist.withValues(alpha: appearP),
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        );
        canvas.restore();
      } else {
        // Shatter particle burst physics for 0.85s after shatterAt.
        if (shatterDt < 0.85 && !reduceFlashing) {
          _drawShatterShards(canvas, rect, shatterDt, seed: 30 + i);
        }

        // Truth Scripture plaque fading & scaling in.
        final tp = ease(Curves.easeOutBack, t, shatterAt + 0.05, shatterAt + 0.48);
        canvas.save();
        canvas.translate(rect.center.dx, rect.center.dy);
        canvas.scale(0.82 + 0.18 * tp);
        canvas.translate(-rect.center.dx, -rect.center.dy);

        final rr = RRect.fromRectAndRadius(rect, const Radius.circular(16));
        canvas.drawRRect(
          rr,
          Paint()
            ..shader = const LinearGradient(
              colors: [Color(0xFF1F3566), KeeperColors.midnight],
            ).createShader(rect),
        );
        canvas.drawRRect(
          rr,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..color = KeeperColors.lampGold.withValues(alpha: tp),
        );
        _drawCenteredText(
          canvas,
          text: '${pair.truth}\n${pair.reference.toUpperCase()}',
          center: rect.center,
          maxWidth: cardW - 28,
          style: TextStyle(
            color: KeeperColors.creamGold.withValues(alpha: tp),
            fontSize: 15,
            height: 1.35,
            fontWeight: FontWeight.w800,
          ),
        );
        canvas.restore();
      }
    }
  }

  void _drawShatterShards(
    Canvas canvas,
    Rect origin,
    double dt, {
    required int seed,
  }) {
    final rnd = math.Random(seed);
    final gravity = 280.0;
    for (var i = 0; i < 18; i++) {
      final sx = origin.left + rnd.nextDouble() * origin.width;
      final sy = origin.top + rnd.nextDouble() * origin.height;
      final angle = rnd.nextDouble() * math.pi * 2;
      final speed = 90 + rnd.nextDouble() * 210;
      final vx = math.cos(angle) * speed;
      final vy = math.sin(angle) * speed - 60;
      final px = sx + vx * dt;
      final py = sy + vy * dt + 0.5 * gravity * dt * dt;
      final alpha = (1.0 - dt / 0.85).clamp(0.0, 1.0);
      final rot = dt * (rnd.nextDouble() * 8 - 4);
      final sz = 5.0 + rnd.nextDouble() * 7.0;

      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(rot);
      final shard = Path()
        ..moveTo(0, -sz)
        ..lineTo(sz * 0.8, sz * 0.6)
        ..lineTo(-sz * 0.7, sz * 0.4)
        ..close();
      canvas.drawPath(
        shard,
        Paint()
          ..color = (i.isEven ? KeeperColors.lampGold : KeeperColors.thornRed)
              .withValues(alpha: alpha * 0.85),
      );
      canvas.restore();
    }
  }

  // ---------------------------------------------------------------------------
  // SCENE 4 (12-15s): THE ARMOR
  // ---------------------------------------------------------------------------
  void _paintArmorScene(Canvas canvas, Size size) {
    _paintDawnScene(canvas, size, dawnProgress: 1.0, darknessOverlay: 0.35);

    final progressMap = <ArmorPieceId, double>{};
    ArmorPiece? latestPiece;
    double latestLockAge = 99;

    for (var i = 0; i < IntroTimeline.armorOrder.length; i++) {
      final id = IntroTimeline.armorOrder[i];
      final lockTime = IntroTimeline.armorLockTimes[i];
      final p = ease(Curves.easeOutBack, t, lockTime - 0.15, lockTime + 0.35);
      progressMap[id] = p;
      if (t >= lockTime - 0.1 && (t - lockTime) < latestLockAge) {
        latestLockAge = t - lockTime;
        latestPiece = kArmorPieces.firstWhere((e) => e.id == id);
      }
    }

    final figCenter = Offset(size.width * 0.5, size.height * 0.54);
    final figScale = math.min(size.width / 320, size.height / 540);

    // Expanding golden lock ring on each armor lock.
    for (final lockTime in IntroTimeline.armorLockTimes) {
      final dt = t - lockTime;
      if (dt >= 0 && dt < 0.55) {
        final p = dt / 0.55;
        canvas.drawCircle(
          figCenter,
          40 + p * 140 * figScale,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4 * (1 - p)
            ..color = KeeperColors.lampGold.withValues(alpha: (1 - p) * 0.85),
        );
      }
    }

    KeeperFigurePainter.paint(
      canvas,
      center: figCenter,
      scale: figScale,
      timeSec: t,
      pieceProgress: progressMap,
      forgedArmor: forgedArmor,
    );

    if (latestPiece != null) {
      _drawCenteredText(
        canvas,
        text: '${latestPiece.name.toUpperCase()}\n${latestPiece.reference}',
        center: Offset(size.width / 2, size.height * 0.16),
        maxWidth: size.width * 0.86,
        style: const TextStyle(
          color: KeeperColors.creamGold,
          fontSize: 17,
          height: 1.35,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.8,
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // SCENE 5 (15-18s): FIFTEEN TRIALS (3D-perspective gate flythrough)
  // ---------------------------------------------------------------------------
  void _paintPortalsScene(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment.center,
          radius: 0.9,
          colors: [KeeperColors.shieldTop, KeeperColors.deepSky],
        ).createShader(rect),
    );

    final progress = seg(t, 15.0, 17.8);
    final cameraZ = progress * (kAllGames.length - 1);
    final cx = size.width / 2;
    final cy = size.height * 0.48;

    // Draw from farthest gate to nearest gate for proper painter's order.
    for (var i = kAllGames.length - 1; i >= 0; i--) {
      final z = i - cameraZ;
      if (z < -0.45 || z > 6.5) continue;

      final depth = 1.0 / (z + 0.85);
      final gateW = size.width * 0.42 * depth;
      final gateH = gateW * 1.35;
      final alpha = (1.0 - (z / 6.5)).clamp(0.0, 1.0) *
          (z < 0 ? (1.0 + z * 2).clamp(0.0, 1.0) : 1.0);
      if (alpha <= 0.02) continue;

      final gateRect = Rect.fromCenter(
        center: Offset(cx, cy),
        width: gateW,
        height: gateH,
      );
      final arch = Path()
        ..moveTo(gateRect.left, gateRect.bottom)
        ..lineTo(gateRect.left, gateRect.top + gateW * 0.45)
        ..arcToPoint(
          Offset(gateRect.right, gateRect.top + gateW * 0.45),
          radius: Radius.circular(gateW * 0.5),
        )
        ..lineTo(gateRect.right, gateRect.bottom)
        ..close();

      final isActive = z.abs() < 0.65;
      canvas.drawPath(
        arch,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (isActive ? 4.5 : 2.2) * depth.clamp(0.4, 1.6)
          ..color = (isActive ? KeeperColors.creamGold : KeeperColors.lampGold)
              .withValues(alpha: alpha),
      );

      if (isActive) {
        _drawCenteredText(
          canvas,
          text: kAllGames[i].name.toUpperCase(),
          center: Offset(cx, gateRect.bottom + 24),
          maxWidth: size.width * 0.8,
          style: TextStyle(
            color: KeeperColors.paleGold.withValues(alpha: alpha),
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.0,
          ),
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // SCENE 6 (18-24s): STAND (Rock pedestal + shield impacts + slow push-in)
  // ---------------------------------------------------------------------------
  void _paintStandScene(Canvas canvas, Size size) {
    _paintDawnScene(canvas, size, dawnProgress: 1.0, darknessOverlay: 0.12);

    final push = 1.0 + 0.08 * seg(t, 18.0, 24.0);
    canvas.save();
    canvas.translate(size.width / 2, size.height * 0.56);
    canvas.scale(push);
    canvas.translate(-size.width / 2, -size.height * 0.56);

    _drawCachedRock(canvas, size);

    final fullArmor = {
      for (final id in ArmorPieceId.values) id: 1.0,
    };
    final figScale = math.min(size.width / 300, size.height / 520);
    final figCenter = Offset(size.width * 0.5, size.height * 0.53);

    KeeperFigurePainter.paint(
      canvas,
      center: figCenter,
      scale: figScale,
      timeSec: t,
      pieceProgress: fullArmor,
      forgedArmor: forgedArmor,
    );

    // Flaming arrows striking the Shield of Faith and breaking into sparks.
    final shieldCenter = figCenter + Offset(-56 * figScale, -8 * figScale);
    for (var i = 0; i < IntroTimeline.shieldImpactTimes.length; i++) {
      final hit = IntroTimeline.shieldImpactTimes[i];
      if (t >= hit - 0.55 && t < hit) {
        final ap = seg(t, hit - 0.55, hit);
        final start = Offset(-30, size.height * (0.28 + i * 0.08));
        final pos = Offset.lerp(start, shieldCenter, ap)!;
        _drawFlamingArrow(canvas, start, pos, shieldCenter);
      } else if (t >= hit && t < hit + 0.65) {
        final dt = t - hit;
        final p = dt / 0.65;
        // Shield ripple ring.
        canvas.drawCircle(
          shieldCenter,
          28 + p * 68,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.5 * (1 - p)
            ..color = KeeperColors.creamGold.withValues(alpha: 1 - p),
        );
        // Deflected golden sparks.
        final rnd = math.Random(70 + i);
        for (var s = 0; s < 12; s++) {
          final ang = math.pi * (0.6 + rnd.nextDouble() * 0.8);
          final dist = (40 + rnd.nextDouble() * 90) * p;
          canvas.drawCircle(
            shieldCenter + Offset(math.cos(ang) * dist, math.sin(ang) * dist + 25 * p * p),
            2.4 * (1 - p * 0.5),
            Paint()..color = KeeperColors.ember.withValues(alpha: 1 - p),
          );
        }
      }
    }

    canvas.restore();
  }

  void _drawCachedRock(Canvas canvas, Size size) {
    if (_rockPicture == null || _rockSize != size) {
      final recorder = ui.PictureRecorder();
      final c = Canvas(recorder, Offset.zero & size);
      final w = size.width;
      final h = size.height;
      final rock = Path()
        ..moveTo(w * 0.14, h)
        ..lineTo(w * 0.24, h * 0.67)
        ..lineTo(w * 0.42, h * 0.64)
        ..lineTo(w * 0.64, h * 0.65)
        ..lineTo(w * 0.78, h * 0.70)
        ..lineTo(w * 0.88, h)
        ..close();
      c.drawPath(
        rock,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF283C6E), KeeperColors.outline],
          ).createShader(Rect.fromLTRB(w * 0.14, h * 0.64, w * 0.88, h)),
      );
      _rockPicture = recorder.endRecording();
      _rockSize = size;
    }
    canvas.drawPicture(_rockPicture!);
  }

  // ---------------------------------------------------------------------------
  // SCENE 7 & 8 (24-28s): THE TITLE & PRESS START (background + sparkles;
  // KeepersLogoCrest widget renders app_icon_1024.png on top in the Stack)
  // ---------------------------------------------------------------------------
  void _paintTitleAndIdleScene(Canvas canvas, Size size) {
    _paintDawnScene(canvas, size, dawnProgress: 1.0, darknessOverlay: 0.48);

    // 4-point sparkles in idle window.
    if (t >= 24.4) {
      final sp = seg(t, 24.4, 28.0);
      final positions = [
        Offset(size.width * 0.16, size.height * 0.22),
        Offset(size.width * 0.84, size.height * 0.25),
        Offset(size.width * 0.20, size.height * 0.56),
        Offset(size.width * 0.82, size.height * 0.53),
      ];
      for (var i = 0; i < positions.length; i++) {
        final pulse = 0.4 + 0.6 * math.sin((sp * 6 + i * 1.4) * math.pi).abs();
        canvas.drawPath(
          sparklePath(positions[i].dx, positions[i].dy, 9 * pulse),
          Paint()..color = KeeperColors.creamGold.withValues(alpha: 0.85 * pulse),
        );
      }
    }
  }

  void _drawFlamingArrow(
    Canvas canvas,
    Offset start,
    Offset tip,
    Offset target,
  ) {
    final dir = (target - start);
    final norm = dir.distance == 0 ? const Offset(1, 0) : dir / dir.distance;
    final tail = tip - norm * 38;

    canvas.drawLine(
      tail,
      tip,
      Paint()
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [
            KeeperColors.ember.withValues(alpha: 0.0),
            KeeperColors.ember,
            KeeperColors.creamGold,
          ],
        ).createShader(Rect.fromPoints(tail, tip)),
    );
    canvas.drawCircle(
      tip,
      5.5,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
        ..color = KeeperColors.ember,
    );
    canvas.drawCircle(tip, 2.5, Paint()..color = Colors.white);
  }

  void _drawCenteredText(
    Canvas canvas, {
    required String text,
    required Offset center,
    required double maxWidth,
    required TextStyle style,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant EntranceCinematicPainter old) =>
      old.t != t ||
      old.reduceFlashing != reduceFlashing ||
      old.forgedArmor.length != forgedArmor.length;
}
