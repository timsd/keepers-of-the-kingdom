import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/keeper_colors.dart';
import '../../data/models/armor_piece.dart';

/// Draws the neutral, faceless, heroic Keeper silhouette with flowing cape
/// and the six Ephesians 6:14-17 armor pieces.
/// [pieceProgress] maps each ArmorPieceId to 0.0 (hidden) .. 1.0 (locked in).
class KeeperFigurePainter {
  const KeeperFigurePainter._();

  static void paint(
    Canvas canvas, {
    required Offset center,
    required double scale,
    required double timeSec,
    required Map<ArmorPieceId, double> pieceProgress,
    required Set<ArmorPieceId> forgedArmor,
    double bodyOpacity = 1.0,
  }) {
    if (bodyOpacity <= 0) return;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);

    // Subtle heroic breathing & cape wave.
    final capeWave = math.sin(timeSec * 3.4) * 10.0;
    final capeWave2 = math.cos(timeSec * 2.6) * 7.0;

    // 1. Flowing cape behind figure.
    final capePath = Path()
      ..moveTo(-36, -68)
      ..quadraticBezierTo(-85 + capeWave * 0.4, 20, -96 + capeWave, 148)
      ..quadraticBezierTo(0, 166 + capeWave2 * 0.5, 96 + capeWave * 0.8, 148)
      ..quadraticBezierTo(82 + capeWave * 0.3, 20, 36, -68)
      ..close();

    canvas.drawPath(
      capePath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A3163), Color(0xFF0A142B)],
        ).createShader(const Rect.fromLTRB(-100, -70, 100, 170))
        ..colorFilter = ColorFilter.mode(
          Colors.white.withValues(alpha: bodyOpacity),
          BlendMode.modulate,
        ),
    );
    canvas.drawPath(
      capePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = KeeperColors.lampGold.withValues(alpha: 0.45 * bodyOpacity),
    );

    // 2. Neutral Keeper silhouette (head, torso, arms, legs) with rim light.
    final bodyPath = Path()
      // Head
      ..addOval(Rect.fromCircle(center: const Offset(0, -104), radius: 28))
      // Shoulders + Torso
      ..moveTo(-46, -68)
      ..quadraticBezierTo(0, -76, 46, -68)
      ..lineTo(38, 22)
      ..lineTo(-38, 22)
      ..close()
      // Left leg
      ..moveTo(-30, 22)
      ..lineTo(-10, 22)
      ..lineTo(-14, 128)
      ..lineTo(-38, 128)
      ..close()
      // Right leg
      ..moveTo(10, 22)
      ..lineTo(30, 22)
      ..lineTo(38, 128)
      ..lineTo(14, 128)
      ..close()
      // Left arm (holding shield)
      ..moveTo(-46, -68)
      ..lineTo(-66, -12)
      ..lineTo(-50, 8)
      ..lineTo(-34, -44)
      ..close()
      // Right arm (sword arm)
      ..moveTo(46, -68)
      ..lineTo(68, -16)
      ..lineTo(52, 8)
      ..lineTo(34, -44)
      ..close();

    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF24407C), Color(0xFF0B1630)],
        ).createShader(const Rect.fromLTRB(-70, -140, 70, 140)),
    );
    canvas.drawPath(
      bodyPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = KeeperColors.mist.withValues(alpha: 0.7 * bodyOpacity),
    );

    // 3. Six Armor Pieces (drawn in order).
    _drawShoes(
      canvas,
      pieceProgress[ArmorPieceId.shoes] ?? 0,
      forgedArmor.contains(ArmorPieceId.shoes),
    );
    _drawBelt(
      canvas,
      pieceProgress[ArmorPieceId.belt] ?? 0,
      forgedArmor.contains(ArmorPieceId.belt),
    );
    _drawBreastplate(
      canvas,
      pieceProgress[ArmorPieceId.breastplate] ?? 0,
      forgedArmor.contains(ArmorPieceId.breastplate),
    );
    _drawHelmet(
      canvas,
      pieceProgress[ArmorPieceId.helmet] ?? 0,
      forgedArmor.contains(ArmorPieceId.helmet),
    );
    _drawSword(
      canvas,
      pieceProgress[ArmorPieceId.sword] ?? 0,
      forgedArmor.contains(ArmorPieceId.sword),
      timeSec,
    );
    _drawShield(
      canvas,
      pieceProgress[ArmorPieceId.shield] ?? 0,
      forgedArmor.contains(ArmorPieceId.shield),
    );

    canvas.restore();
  }

  static void _paintArmorPath(
    Canvas canvas,
    Path path,
    double p,
    bool isForged,
  ) {
    if (p <= 0) return;
    final fillAlpha = ((p - 0.35) / 0.65).clamp(0.0, 1.0);
    final outlineAlpha = (p / 0.45).clamp(0.0, 1.0);
    final bounds = path.getBounds();

    if (isForged && fillAlpha > 0.5) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6)
          ..color = KeeperColors.lampGold.withValues(alpha: 0.45 * fillAlpha),
      );
    }

    if (fillAlpha > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              KeeperColors.creamGold.withValues(alpha: fillAlpha),
              KeeperColors.lampGold.withValues(alpha: fillAlpha),
              KeeperColors.deepGold.withValues(alpha: fillAlpha),
            ],
          ).createShader(bounds),
      );
    }

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeJoin = StrokeJoin.round
        ..color = (fillAlpha > 0.6 ? KeeperColors.outline : KeeperColors.lampGold)
            .withValues(alpha: outlineAlpha),
    );
  }

  static void _drawBelt(Canvas canvas, double p, bool forged) {
    if (p <= 0) return;
    final belt = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTRB(-39, 12, 39, 28),
          const Radius.circular(4),
        ),
      );
    _paintArmorPath(canvas, belt, p, forged);
    if (p > 0.5) {
      final buckle = Path()
        ..moveTo(0, 8)
        ..lineTo(12, 20)
        ..lineTo(0, 32)
        ..lineTo(-12, 20)
        ..close();
      canvas.drawPath(
        buckle,
        Paint()..color = KeeperColors.creamGold.withValues(alpha: p),
      );
      canvas.drawPath(
        buckle,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = KeeperColors.outline.withValues(alpha: p),
      );
    }
  }

  static void _drawBreastplate(Canvas canvas, double p, bool forged) {
    if (p <= 0) return;
    final plate = Path()
      ..moveTo(-42, -64)
      ..quadraticBezierTo(0, -72, 42, -64)
      ..lineTo(35, 10)
      ..quadraticBezierTo(0, 18, -35, 10)
      ..close();
    _paintArmorPath(canvas, plate, p, forged);

    if (p > 0.6) {
      // Small crown emblem on chest.
      final crown = Path()
        ..moveTo(-14, -22)
        ..lineTo(-14, -38)
        ..lineTo(-6, -30)
        ..lineTo(0, -42)
        ..lineTo(6, -30)
        ..lineTo(14, -38)
        ..lineTo(14, -22)
        ..close();
      canvas.drawPath(
        crown,
        Paint()..color = KeeperColors.midnight.withValues(alpha: p),
      );
    }
  }

  static void _drawShoes(Canvas canvas, double p, bool forged) {
    if (p <= 0) return;
    final leftBoot = Path()
      ..moveTo(-36, 98)
      ..lineTo(-13, 98)
      ..lineTo(-10, 134)
      ..lineTo(-42, 134)
      ..close();
    final rightBoot = Path()
      ..moveTo(13, 98)
      ..lineTo(36, 98)
      ..lineTo(42, 134)
      ..lineTo(10, 134)
      ..close();
    _paintArmorPath(canvas, leftBoot, p, forged);
    _paintArmorPath(canvas, rightBoot, p, forged);
  }

  static void _drawHelmet(Canvas canvas, double p, bool forged) {
    if (p <= 0) return;
    final helm = Path()
      ..moveTo(-30, -98)
      ..quadraticBezierTo(-30, -142, 0, -144)
      ..quadraticBezierTo(30, -142, 30, -98)
      ..lineTo(24, -78)
      ..lineTo(10, -82)
      ..lineTo(10, -96)
      ..lineTo(-10, -96)
      ..lineTo(-10, -82)
      ..lineTo(-24, -78)
      ..close();
    _paintArmorPath(canvas, helm, p, forged);
    if (p > 0.65) {
      canvas.drawLine(
        const Offset(0, -134),
        const Offset(0, -104),
        Paint()
          ..strokeWidth = 3.5
          ..color = KeeperColors.midnight.withValues(alpha: p),
      );
      canvas.drawLine(
        const Offset(-10, -122),
        const Offset(10, -122),
        Paint()
          ..strokeWidth = 3.5
          ..color = KeeperColors.midnight.withValues(alpha: p),
      );
    }
  }

  static void _drawSword(
    Canvas canvas,
    double p,
    bool forged,
    double timeSec,
  ) {
    if (p <= 0) return;
    // Glowing blade raised at right side.
    final blade = Path()
      ..moveTo(58, -12)
      ..lineTo(66, -12)
      ..lineTo(74, -126)
      ..lineTo(62, -146)
      ..lineTo(50, -126)
      ..close();
    final guard = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTRB(44, -14, 80, -4),
          const Radius.circular(3),
        ),
      );

    final glowAlpha = (0.35 + 0.2 * math.sin(timeSec * 5)) * p;
    canvas.drawPath(
      blade,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
        ..color = KeeperColors.creamGold.withValues(alpha: glowAlpha),
    );
    _paintArmorPath(canvas, blade, p, forged);
    _paintArmorPath(canvas, guard, p, forged);
  }

  static void _drawShield(Canvas canvas, double p, bool forged) {
    if (p <= 0) return;
    const center = Offset(-56, -8);
    final fillAlpha = ((p - 0.35) / 0.65).clamp(0.0, 1.0);
    if (fillAlpha > 0) {
      canvas.drawCircle(
        center,
        40,
        Paint()
          ..shader = const RadialGradient(
            colors: [KeeperColors.shieldTop, KeeperColors.midnight],
          ).createShader(Rect.fromCircle(center: center, radius: 40))
          ..colorFilter = ColorFilter.mode(
            Colors.white.withValues(alpha: fillAlpha),
            BlendMode.modulate,
          ),
      );
      // Cross emblem on Shield of Faith.
      final crossPaint = Paint()
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = KeeperColors.lampGold.withValues(alpha: fillAlpha);
      canvas.drawLine(
        center + const Offset(0, -22),
        center + const Offset(0, 22),
        crossPaint,
      );
      canvas.drawLine(
        center + const Offset(-16, -4),
        center + const Offset(16, -4),
        crossPaint,
      );
    }

    canvas.drawCircle(
      center,
      40,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = forged ? 7 : 5.5
        ..color = KeeperColors.lampGold.withValues(alpha: p),
    );
  }
}
