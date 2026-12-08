import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils/game_constants.dart';
import '../systems/gameplay_controller.dart';

/// Interactive Level 6 cooking pot & wooden stirring spoon on the Flame canvas.
/// Players tap or stir directly across the pot instead of using a bottom text button.
class JamPotComponent extends PositionComponent
    with TapCallbacks, DragCallbacks {
  JamPotComponent({
    required this.controller,
    required Vector2 position,
    Vector2? potSize,
  }) : super(
          position: position,
          size: potSize ?? Vector2(220, 170),
          anchor: Anchor.center,
          priority: 6,
        ) {
    _cuePainter = TextPainter(
      text: const TextSpan(
        text: 'แตะหรือวนนิ้วบนหม้อเพื่อคนกวน',
        style: TextStyle(
          color: GameColors.woodBrown,
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
  }

  final GameplayController controller;
  late final TextPainter _cuePainter;

  double _spoonAngle = 0.0;
  double _stirBoost = 0.0;
  double _steamPhase = 0.0;
  double _dragTravel = 0.0;

  @override
  void update(double dt) {
    super.update(dt);
    final safeDt = dt.clamp(0.0, 0.05);
    _steamPhase += safeDt * 3.0;
    if (_stirBoost > 0.0) {
      _spoonAngle += safeDt * (3.5 + _stirBoost * 7.0);
      _stirBoost = (_stirBoost - safeDt * 2.2).clamp(0.0, 1.0);
    } else {
      _spoonAngle += safeDt * 0.55;
    }
  }

  @override
  void onTapUp(TapUpEvent event) {
    _triggerStir();
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    _spoonAngle += event.localDelta.x * 0.03 + event.localDelta.y * 0.02;
    _dragTravel += event.localDelta.length;
    if (_dragTravel >= 90.0) {
      _dragTravel = 0.0;
      _triggerStir();
    }
  }

  void _triggerStir() {
    controller.stirJamPot();
    _stirBoost = 1.0;
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final cx = w / 2;
    final potCy = h * 0.52;
    final unsafeHeat = !controller.isJamHeatSafe;

    // Stovetop burner glow & flames underneath
    final burnerRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, potCy + 48), width: 120, height: 14),
      const Radius.circular(7),
    );
    canvas.drawRRect(burnerRect, Paint()..color = const Color(0xFF455A64));

    final flameCount = 5;
    final flameColor =
        unsafeHeat ? GameColors.dangerRed : GameColors.orangePrimary;
    for (int i = 0; i < flameCount; i++) {
      final fx = cx - 36 + i * 18;
      final wobble = math.sin(_steamPhase * 2.4 + i) * 2.5;
      final flame = Path()
        ..moveTo(fx - 6, potCy + 42)
        ..quadraticBezierTo(fx + wobble, potCy + 24, fx + 6, potCy + 42)
        ..close();
      canvas.drawPath(flame, Paint()..color = flameColor);
    }

    // Pot contact shadow & handles
    final handlePaint = Paint()..color = const Color(0xFF546E7A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx - 72, potCy - 8), width: 22, height: 12),
        const Radius.circular(6),
      ),
      handlePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx + 72, potCy - 8), width: 22, height: 12),
        const Radius.circular(6),
      ),
      handlePaint,
    );

    // Pot body
    final potBody = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, potCy + 6), width: 134, height: 74),
      const Radius.circular(18),
    );
    canvas.drawRRect(potBody, Paint()..color = const Color(0xFF78909C));
    canvas.drawRRect(
      potBody,
      Paint()
        ..color = unsafeHeat ? GameColors.dangerRed : GameColors.woodBrown
        ..style = PaintingStyle.stroke
        ..strokeWidth = unsafeHeat ? 3.2 : 2.4,
    );

    // Open pot rim & golden fruit jam surface inside
    final rimRect = Rect.fromCenter(
      center: Offset(cx, potCy - 24),
      width: 134,
      height: 36,
    );
    canvas.drawOval(rimRect, Paint()..color = const Color(0xFFB0BEC5));
    canvas.drawOval(
      rimRect,
      Paint()
        ..color = GameColors.woodBrown
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    final jamRect = Rect.fromCenter(
      center: Offset(cx, potCy - 22),
      width: 114,
      height: 24,
    );
    canvas.drawOval(
      jamRect,
      Paint()
        ..color = unsafeHeat
            ? const Color(0xFFE65100)
            : const Color(0xFFFFB300),
    );

    // Swirl ripple inside jam
    final swirlOffset = Offset(math.cos(_spoonAngle) * 26, math.sin(_spoonAngle) * 5);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, potCy - 22) + swirlOffset * 0.45,
        width: 46,
        height: 10,
      ),
      Paint()
        ..color = const Color(0xFFFFE082).withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Wooden stirring spoon orbiting inside pot
    final tip = Offset(cx, potCy - 22) + swirlOffset;
    final handleTop = Offset(cx + swirlOffset.dx * 1.45, potCy - 72);
    canvas.drawLine(
      tip,
      handleTop,
      Paint()
        ..color = GameColors.woodWarm
        ..strokeWidth = 7.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      tip,
      handleTop,
      Paint()
        ..color = GameColors.woodBrown
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    // Gentle rising steam puffs
    for (int i = 0; i < 3; i++) {
      final cycle = (_steamPhase * 0.4 + i * 0.33) % 1.0;
      final sy = potCy - 34 - cycle * 32;
      final sx = cx - 22 + i * 22 + math.sin(_steamPhase + i) * 5;
      canvas.drawCircle(
        Offset(sx, sy),
        5 + cycle * 4,
        Paint()..color = Colors.white.withValues(alpha: (1.0 - cycle) * 0.55),
      );
    }

    _cuePainter.paint(canvas, Offset((w - _cuePainter.width) / 2, h - 18));
  }
}
