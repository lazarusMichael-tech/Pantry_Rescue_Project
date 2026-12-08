import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils/game_constants.dart';

/// 2D Cartoon Rescue Kitchen background drawn directly onto Flame canvas.
/// Visually separates kitchen theme props from gameplay logic so sprite assets
/// can replace painted shapes seamlessly in the future.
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

    // 1. Upper tiled rescue kitchen wall
    final wallPaint = Paint()..color = _wallTint();
    canvas.drawRect(Rect.fromLTWH(0, 0, w, counterTop + 10), wallPaint);

    // Subtle kitchen tile grid
    final tilePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 1.2;
    const tileStep = 44.0;
    for (double x = 0; x < w; x += tileStep) {
      canvas.drawLine(Offset(x, 0), Offset(x, counterTop), tilePaint);
    }
    for (double y = 0; y < counterTop; y += tileStep) {
      canvas.drawLine(Offset(0, y), Offset(w, y), tilePaint);
    }

    // Theme accent decoration in background
    _drawThemeBackdrop(canvas, w, h);

    // 2. Kitchen window on upper wall
    final windowRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.36, h * 0.12, w * 0.28, h * 0.24),
      const Radius.circular(14),
    );
    canvas.drawRRect(
      windowRect,
      Paint()..color = _windowColor(),
    );
    canvas.drawRRect(
      windowRect,
      Paint()
        ..color = GameColors.woodLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );

    // Sunburst or kitchen warmth inside window
    if (themeKey == 'sun' || themeKey == 'tutorial' || themeKey == 'finale') {
      canvas.drawCircle(
        Offset(w * 0.56, h * 0.20),
        16,
        Paint()..color = GameColors.yellowLight,
      );
    }

    // 3. Wooden countertop surface (spacious surface for tray & drop stations)
    canvas.drawRect(
      Rect.fromLTWH(0, counterTop, w, 16),
      Paint()..color = const Color(0xFFB69076),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, counterTop + 16, w, h - counterTop - 16),
      Paint()..color = const Color(0xFFE6D7C3),
    );
    // Subtle wood plank horizontal lines
    final grainPaint = Paint()
      ..color = GameColors.woodLight.withValues(alpha: 0.18)
      ..strokeWidth = 1.5;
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
        ..strokeWidth = 3,
    );
  }

  Color _wallTint() {
    switch (themeKey) {
      case 'sun':
        return const Color(0xFFFFF3CD);
      case 'oven':
        return const Color(0xFFFFEDE0);
      case 'pickle':
      case 'ferment':
        return const Color(0xFFE9F7EF);
      case 'relief':
        return const Color(0xFFE3F2FD);
      case 'finale':
        return const Color(0xFFF3F8E9);
      default:
        return GameColors.creamBackground;
    }
  }

  Color _windowColor() {
    if (themeKey == 'sun') return const Color(0xFFB3E5FC);
    if (themeKey == 'oven') return const Color(0xFFFFE0B2);
    return const Color(0xFFE1F5FE);
  }

  void _drawThemeBackdrop(Canvas canvas, double w, double h) {
    final accentPaint = Paint()
      ..color = GameColors.greenLight.withValues(alpha: 0.08);
    canvas.drawCircle(Offset(w * 0.14, h * 0.25), 58, accentPaint);
    canvas.drawCircle(Offset(w * 0.86, h * 0.25), 58, accentPaint);
  }
}
