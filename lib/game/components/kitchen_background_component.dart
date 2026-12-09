import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils/game_constants.dart';

/// 2D Cozy Cartoon Rescue Kitchen background drawn directly onto Flame canvas.
/// Features timber wall shelving with pickled jars & hanging herbs/chilies,
/// cottage window with soft diagonal sunbeams, theme-specific accents, and
/// beveled oak countertop while keeping the central drag workspace clear.
class KitchenBackgroundComponent extends PositionComponent {
  KitchenBackgroundComponent({
    required this.themeKey,
    required Vector2 gameSize,
  }) : super(size: gameSize, position: Vector2.zero(), priority: 0);

  String themeKey;

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    if (w <= 0 || h <= 0) return;

    final counterTop = h * 0.46;

    // 1. Warm tiled rescue kitchen upper wall
    final wallRect = Rect.fromLTWH(0, 0, w, counterTop + 10);
    canvas.drawRect(
      wallRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_wallTopTint(), _wallTint()],
        ).createShader(wallRect),
    );

    // Kitchen wall tile grid + subtle mortar highlight
    final tilePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.34)
      ..strokeWidth = 1.1;
    const tileStep = 40.0;
    for (double x = 0; x < w; x += tileStep) {
      canvas.drawLine(Offset(x, 0), Offset(x, counterTop), tilePaint);
    }
    for (double y = 0; y < counterTop; y += tileStep) {
      canvas.drawLine(Offset(0, y), Offset(w, y), tilePaint);
    }

    // 2. Framed Cottage Kitchen Window (center) with warm sunlight beam
    final winLeft = w * 0.36;
    final winTop = h * 0.11;
    final winW = w * 0.28;
    final winH = h * 0.25;
    final windowRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(winLeft, winTop, winW, winH),
      const Radius.circular(14),
    );
    canvas.drawRRect(
      windowRect.shift(const Offset(0, 3)),
      Paint()..color = GameColors.woodBrown.withValues(alpha: 0.14),
    );
    canvas.drawRRect(windowRect, Paint()..color = _windowColor());

    // Sky / warm sun inside window
    canvas.save();
    canvas.clipRRect(windowRect);
    if (themeKey == 'sun' || themeKey == 'tutorial' || themeKey == 'finale') {
      canvas.drawCircle(
        Offset(winLeft + winW * 0.72, winTop + winH * 0.34),
        math.min(winW, winH) * 0.22,
        Paint()..color = GameColors.yellowLight,
      );
    }
    // Soft puffy window clouds
    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.55);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(winLeft + winW * 0.28, winTop + winH * 0.38),
        width: winW * 0.32,
        height: winH * 0.22,
      ),
      cloudPaint,
    );
    // Window wooden crossbars
    final barPaint = Paint()
      ..color = GameColors.woodLight
      ..strokeWidth = 2.6;
    canvas.drawLine(
      Offset(winLeft + winW * 0.5, winTop),
      Offset(winLeft + winW * 0.5, winTop + winH),
      barPaint,
    );
    canvas.drawLine(
      Offset(winLeft, winTop + winH * 0.52),
      Offset(winLeft + winW, winTop + winH * 0.52),
      barPaint,
    );
    canvas.restore();

    canvas.drawRRect(
      windowRect,
      Paint()
        ..color = GameColors.woodLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0,
    );

    // Soft diagonal sunbeam filtering down from window
    final beamPath = Path()
      ..moveTo(winLeft + 10, winTop + winH)
      ..lineTo(winLeft + winW - 8, winTop + winH)
      ..lineTo(winLeft + winW + w * 0.10, counterTop)
      ..lineTo(winLeft - w * 0.04, counterTop)
      ..close();
    canvas.drawPath(
      beamPath,
      Paint()..color = const Color(0xFFFFF9C4).withValues(alpha: 0.24),
    );

    // 3. Left Wooden Wall Shelf with Jars & Hanging Chili / Herb Bundle
    _drawWallShelfAndJars(canvas, w, h, leftSide: true);

    // 4. Right Wooden Wall Shelf with Spice Jars & Hanging Herbs
    _drawWallShelfAndJars(canvas, w, h, leftSide: false);

    // 5. Beveled Timber Countertop + Warm Counter Surface
    canvas.drawRect(
      Rect.fromLTWH(0, counterTop, w, 15),
      Paint()..color = const Color(0xFFA97F63),
    );
    canvas.drawLine(
      Offset(0, counterTop + 2.5),
      Offset(w, counterTop + 2.5),
      Paint()
        ..color = const Color(0xFFFFE8CE).withValues(alpha: 0.45)
        ..strokeWidth = 2.0,
    );
    final counterSurface =
        Rect.fromLTWH(0, counterTop + 15, w, h - counterTop - 15);
    canvas.drawRect(
      counterSurface,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFECDCC8), Color(0xFFE1CCB2)],
        ).createShader(counterSurface),
    );
    // Subtle wood plank horizontal lines
    final grainPaint = Paint()
      ..color = GameColors.woodLight.withValues(alpha: 0.18)
      ..strokeWidth = 1.4;
    canvas.drawLine(
      Offset(0, counterTop + h * 0.16),
      Offset(w, counterTop + h * 0.16),
      grainPaint,
    );
    canvas.drawLine(
      Offset(0, counterTop + h * 0.34),
      Offset(w, counterTop + h * 0.34),
      grainPaint,
    );
    canvas.drawLine(
      Offset(0, counterTop),
      Offset(w, counterTop),
      Paint()
        ..color = GameColors.woodBrown
        ..strokeWidth = 2.8,
    );
  }

  void _drawWallShelfAndJars(
    Canvas canvas,
    double w,
    double h, {
    required bool leftSide,
  }) {
    final shelfX = leftSide ? w * 0.05 : w * 0.69;
    final shelfW = w * 0.25;
    final shelfY = h * 0.26;
    if (shelfW < 40) return;

    // Shelf board
    final shelfRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(shelfX, shelfY, shelfW, 8),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      shelfRect.shift(const Offset(0, 2)),
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );
    canvas.drawRRect(shelfRect, Paint()..color = GameColors.woodLight);
    canvas.drawRRect(
      shelfRect,
      Paint()
        ..color = GameColors.woodBrown
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Shelf brackets
    for (final bx in [shelfX + shelfW * 0.18, shelfX + shelfW * 0.82]) {
      canvas.drawLine(
        Offset(bx, shelfY + 8),
        Offset(bx, shelfY + 18),
        Paint()
          ..color = GameColors.woodBrown
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // Mini preserved jars on shelf (cucumber green, chili red, golden mango)
    final jarColors = leftSide
        ? const [Color(0xFF81C784), Color(0xFFFFB74D), Color(0xFF4DB6AC)]
        : const [Color(0xFFE57373), Color(0xFFFFD54F), Color(0xFFA5D6A7)];
    for (int i = 0; i < jarColors.length; i++) {
      final jx = shelfX + shelfW * (0.20 + i * 0.28);
      final jarBody = RRect.fromRectAndRadius(
        Rect.fromLTWH(jx - 9, shelfY - 24, 18, 24),
        const Radius.circular(5),
      );
      canvas.drawRRect(jarBody, Paint()..color = const Color(0xFFE0F7FA));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(jx - 7, shelfY - 17, 14, 15),
          const Radius.circular(3),
        ),
        Paint()..color = jarColors[i].withValues(alpha: 0.85),
      );
      canvas.drawRRect(
        jarBody,
        Paint()
          ..color = GameColors.woodBrown
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(jx - 8, shelfY - 28, 16, 6),
          const Radius.circular(2),
        ),
        Paint()..color = GameColors.orangePrimary,
      );
    }

    // Hanging dried herb / chili garnish beneath one side of shelf
    final hangX = leftSide ? shelfX + shelfW * 0.14 : shelfX + shelfW * 0.86;
    canvas.drawLine(
      Offset(hangX, shelfY + 8),
      Offset(hangX, shelfY + 26),
      Paint()
        ..color = GameColors.woodBrown
        ..strokeWidth = 1.5,
    );
    final leafColor = leftSide ? GameColors.greenPrimary : GameColors.dangerRed;
    for (int k = 0; k < 3; k++) {
      canvas.save();
      canvas.translate(hangX + (k - 1) * 4.5, shelfY + 28 + (k % 2) * 3);
      canvas.rotate((k - 1) * 0.28);
      canvas.drawOval(
        const Rect.fromLTWH(-3, -2, 6, 13),
        Paint()..color = leafColor.withValues(alpha: 0.82),
      );
      canvas.restore();
    }
  }

  Color _wallTopTint() {
    switch (themeKey) {
      case 'sun':
        return const Color(0xFFFFF8DC);
      case 'oven':
        return const Color(0xFFFFF1E6);
      case 'pickle':
      case 'ferment':
        return const Color(0xFFEBF9F1);
      case 'relief':
        return const Color(0xFFE9F4FE);
      case 'finale':
        return const Color(0xFFF6FAEE);
      default:
        return const Color(0xFFFFFBF0);
    }
  }

  Color _wallTint() {
    switch (themeKey) {
      case 'sun':
        return const Color(0xFFFFF0C2);
      case 'oven':
        return const Color(0xFFFFE5D0);
      case 'pickle':
      case 'ferment':
        return const Color(0xFFE0F2EA);
      case 'relief':
        return const Color(0xFFDCF0FD);
      case 'finale':
        return const Color(0xFFECF5DC);
      default:
        return GameColors.creamBackground;
    }
  }

  Color _windowColor() {
    if (themeKey == 'sun') return const Color(0xFFB3E5FC);
    if (themeKey == 'oven') return const Color(0xFFFFE0B2);
    return const Color(0xFFD7F2FE);
  }
}
