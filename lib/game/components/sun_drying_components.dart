import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/ingredient.dart';
import '../../utils/game_constants.dart';
import '../systems/gameplay_controller.dart';
import 'ingredient_token_component.dart';

/// Interactive elevated bamboo drying rack in Level 3.
/// Tapping the rack directly flips the sun-dried fish and chili evenly.
class SunDryingRackComponent extends PositionComponent with TapCallbacks {
  SunDryingRackComponent({
    required this.controller,
    required Vector2 position,
    required Vector2 size,
  }) : super(
          position: position,
          size: size,
          anchor: Anchor.center,
          priority: 6,
        ) {
    _needNetPainter = _makePainter(
      'กางมุ้งทางซ้ายก่อน แล้วแตะตะแกรงเพื่อพลิก!',
      GameColors.woodBrown,
    );
    _flipReadyPainters = [
      for (int i = 0; i <= controller.sunFlipsTarget; i++)
        _makePainter(
          i >= controller.sunFlipsTarget
              ? 'พลิกด้านทั่วถึงแล้ว ($i/${controller.sunFlipsTarget}) ✓'
              : 'แตะตะแกรงเพื่อพลิกด้านรับแดด ($i/${controller.sunFlipsTarget})',
          i >= controller.sunFlipsTarget
              ? GameColors.greenPrimary
              : GameColors.cleanTeal,
        ),
    ];
  }

  final GameplayController controller;
  late final TextPainter _needNetPainter;
  late final List<TextPainter> _flipReadyPainters;
  double _flipAnim = 0.0;

  static TextPainter _makePainter(String text, Color color) {
    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_flipAnim > 0.0) {
      _flipAnim = (_flipAnim - dt * 3.2).clamp(0.0, 1.0);
    }
  }

  @override
  void onTapUp(TapUpEvent event) {
    final beforeFlips = controller.sunFlips;
    controller.flipSunFood();
    if (controller.sunFlips > beforeFlips) {
      _flipAnim = 1.0;
    }
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final rackRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(8, 12, w - 16, h - 34),
      const Radius.circular(18),
    );

    // Rack wooden legs shadow & legs
    final legPaint = Paint()..color = GameColors.woodBrown;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(24, h - 24, 10, 14),
        const Radius.circular(3),
      ),
      legPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w - 34, h - 24, 10, 14),
        const Radius.circular(3),
      ),
      legPaint,
    );

    // Soft drop shadow
    canvas.drawRRect(
      rackRect.shift(const Offset(0, 4)),
      Paint()..color = Colors.black.withValues(alpha: 0.14),
    );

    // Elevated bamboo weave base
    canvas.drawRRect(rackRect, Paint()..color = const Color(0xFFF3DFA2));
    final weavePaint = Paint()
      ..color = GameColors.woodWarm.withValues(alpha: 0.35)
      ..strokeWidth = 1.4;
    for (double x = 22; x < w - 20; x += 20) {
      canvas.drawLine(Offset(x, 16), Offset(x, h - 26), weavePaint);
    }
    for (double y = 26; y < h - 26; y += 18) {
      canvas.drawLine(Offset(14, y), Offset(w - 14, y), weavePaint);
    }
    canvas.drawRRect(
      rackRect,
      Paint()
        ..color = GameColors.woodBrown
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );

    // Sun-drying fish & red chilies arranged across the rack with flip pulse
    final flipScaleY =
        _flipAnim > 0 ? (1.0 - math.sin(_flipAnim * math.pi) * 0.65) : 1.0;
    final foodCy = (12 + (h - 34) * 0.5);
    canvas.save();
    canvas.translate(w * 0.5, foodCy);
    canvas.scale(1.0, flipScaleY.clamp(0.25, 1.0));
    canvas.translate(-w * 0.5, -foodCy);

    drawCartoonFoodGlyph(
      canvas: canvas,
      center: Offset(w * 0.28, foodCy),
      radius: 26,
      visualKey: 'fish',
      spoilageSign: SpoilageSign.none,
    );
    drawCartoonFoodGlyph(
      canvas: canvas,
      center: Offset(w * 0.50, foodCy - 4),
      radius: 24,
      visualKey: 'chili',
      spoilageSign: SpoilageSign.none,
    );
    drawCartoonFoodGlyph(
      canvas: canvas,
      center: Offset(w * 0.72, foodCy + 2),
      radius: 25,
      visualKey: 'fish',
      spoilageSign: SpoilageSign.none,
    );
    canvas.restore();

    // Deployed translucent protective hygiene mesh net over the rack
    if (controller.sunNetCovered) {
      canvas.drawRRect(
        rackRect,
        Paint()..color = GameColors.cleanTeal.withValues(alpha: 0.14),
      );
      final meshPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.72)
        ..strokeWidth = 1.2;
      for (double x = 18; x < w - 14; x += 14) {
        canvas.drawLine(Offset(x, 15), Offset(x, h - 25), meshPaint);
      }
      for (double y = 20; y < h - 24; y += 14) {
        canvas.drawLine(Offset(12, y), Offset(w - 12, y), meshPaint);
      }
      canvas.drawRRect(
        rackRect,
        Paint()
          ..color = GameColors.cleanTeal
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
    }

    // Cached caption underneath rack
    final caption = controller.sunNetCovered
        ? _flipReadyPainters[
            controller.sunFlips.clamp(0, _flipReadyPainters.length - 1)]
        : _needNetPainter;
    caption.paint(canvas, Offset((w - caption.width) / 2, h - 18));
  }
}

/// Interactive rolled-up hygiene mesh net beside the rack in Level 3.
/// Tapping it deploys the protective net directly over the sun-drying rack.
class MeshNetControlComponent extends PositionComponent with TapCallbacks {
  MeshNetControlComponent({
    required this.controller,
    required Vector2 position,
  }) : super(
          position: position,
          size: Vector2(96, 92),
          anchor: Anchor.center,
          priority: 8,
        ) {
    _uncoveredPainter = _buildLabel('แตะกางมุ้ง!', GameColors.orangePrimary);
    _coveredPainter = _buildLabel('กางมุ้งแล้ว ✓', GameColors.greenPrimary);
  }

  final GameplayController controller;
  late final TextPainter _uncoveredPainter;
  late final TextPainter _coveredPainter;
  double _pulsePhase = 0.0;

  static TextPainter _buildLabel(String text, Color color) {
    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!controller.sunNetCovered) {
      _pulsePhase += dt * 4.2;
    }
  }

  @override
  void onTapUp(TapUpEvent event) {
    if (!controller.sunNetCovered) {
      controller.coverSunNet();
    }
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final covered = controller.sunNetCovered;
    final scale = covered ? 1.0 : (1.0 + math.sin(_pulsePhase) * 0.04);

    canvas.save();
    canvas.translate(w / 2, h * 0.42);
    canvas.scale(scale);
    canvas.translate(-w / 2, -h * 0.42);

    final badgeRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w / 2, h * 0.42), width: 78, height: 56),
      const Radius.circular(14),
    );
    canvas.drawRRect(
      badgeRect.shift(const Offset(0, 3)),
      Paint()..color = Colors.black.withValues(alpha: 0.14),
    );
    canvas.drawRRect(
      badgeRect,
      Paint()
        ..color = covered ? GameColors.greenSoft : const Color(0xFFE0F2F1),
    );
    canvas.drawRRect(
      badgeRect,
      Paint()
        ..color = covered ? GameColors.greenPrimary : GameColors.cleanTeal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    // Rolled mesh net handle icon
    final rollRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w / 2, h * 0.42), width: 48, height: 20),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      rollRect,
      Paint()
        ..color = covered ? GameColors.greenLight : GameColors.cleanTeal,
    );
    canvas.drawRRect(
      rollRect,
      Paint()
        ..color = GameColors.woodBrown
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    // Mesh cross-lines on the roll
    final meshLine = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..strokeWidth = 1.3;
    for (double x = w / 2 - 16; x <= w / 2 + 16; x += 8) {
      canvas.drawLine(Offset(x, h * 0.42 - 8), Offset(x, h * 0.42 + 8), meshLine);
    }

    canvas.restore();

    final painter = covered ? _coveredPainter : _uncoveredPainter;
    painter.paint(canvas, Offset((w - painter.width) / 2, h - 18));
  }
}

/// Continuously wandering & wing-flapping fly target for Level 3 Sun Drying.
/// Flies follow smooth sine-modulated curved flight paths, turn smoothly at
/// playfield boundaries, and must be tapped directly on the canvas to swat.
class MovingFlyComponent extends PositionComponent with TapCallbacks {
  MovingFlyComponent({
    required Vector2 position,
    required this.flightBounds,
    required this.onSwat,
    math.Random? random,
  })  : _rng = random ?? math.Random(),
        super(
          position: position.clone(),
          size: Vector2(58, 58),
          anchor: Anchor.center,
          priority: 20,
        ) {
    _heading = _rng.nextDouble() * math.pi * 2;
    _speed = 82.0 + _rng.nextDouble() * 32.0;
    _turnPhase = _rng.nextDouble() * math.pi * 2;
    _turnFreq = 1.6 + _rng.nextDouble() * 0.9;
    _wingPhase = _rng.nextDouble() * math.pi * 2;
    _targetTurnRate = (_rng.nextDouble() * 2 - 1) * 1.15;
    _currentTurnRate = _targetTurnRate;
    _resteerInterval = 1.1 + _rng.nextDouble();
    _clampToBounds();
  }

  final Rect flightBounds;
  final VoidCallback onSwat;
  final math.Random _rng;

  double _heading = 0.0;
  double _speed = 86.0;
  double _turnPhase = 0.0;
  double _turnFreq = 2.0;
  double _wingPhase = 0.0;
  double _currentTurnRate = 0.0;
  double _targetTurnRate = 0.0;
  double _resteerTimer = 0.0;
  double _resteerInterval = 1.4;
  bool _swatted = false;

  double get heading => _heading;

  @override
  void update(double dt) {
    super.update(dt);
    if (_swatted) return;
    final safeDt = dt.clamp(0.0, 0.05);

    _wingPhase += safeDt * 34.0;
    _turnPhase += safeDt * _turnFreq;
    _resteerTimer += safeDt;
    if (_resteerTimer >= _resteerInterval) {
      _resteerTimer = 0.0;
      _resteerInterval = 1.1 + _rng.nextDouble();
      _targetTurnRate = (_rng.nextDouble() * 2 - 1) * 1.15;
    }

    _currentTurnRate += (_targetTurnRate - _currentTurnRate) * (safeDt * 3.0).clamp(0.0, 1.0);

    // Wide organic curved roaming across the drying zone
    _heading += (_currentTurnRate + math.sin(_turnPhase) * 0.85) * safeDt;

    // Soft steering back toward flightBounds center when approaching edges
    const margin = 24.0;
    final nearEdge = position.x < flightBounds.left + margin ||
        position.x > flightBounds.right - margin ||
        position.y < flightBounds.top + margin ||
        position.y > flightBounds.bottom - margin;
    if (nearEdge) {
      final toCenterAngle = math.atan2(
        flightBounds.center.dy - position.y,
        flightBounds.center.dx - position.x,
      );
      var diff = toCenterAngle - _heading;
      while (diff > math.pi) {
        diff -= math.pi * 2;
      }
      while (diff < -math.pi) {
        diff += math.pi * 2;
      }
      _heading += diff * (safeDt * 4.5).clamp(0.0, 1.0);
    }

    var vx = math.cos(_heading) * _speed;
    var vy = math.sin(_heading) * _speed;

    position.x += vx * safeDt;
    position.y += vy * safeDt;

    bool turned = false;
    final minX = flightBounds.left;
    final maxX = math.max(flightBounds.left, flightBounds.right);
    final minY = flightBounds.top;
    final maxY = math.max(flightBounds.top, flightBounds.bottom);

    if (position.x <= minX) {
      position.x = minX;
      vx = vx.abs();
      turned = true;
    } else if (position.x >= maxX) {
      position.x = maxX;
      vx = -vx.abs();
      turned = true;
    }

    if (position.y <= minY) {
      position.y = minY;
      vy = vy.abs();
      turned = true;
    } else if (position.y >= maxY) {
      position.y = maxY;
      vy = -vy.abs();
      turned = true;
    }

    if (turned) {
      _heading = math.atan2(vy, vx);
    }
  }

  void _clampToBounds() {
    position.x = position.x
        .clamp(flightBounds.left, math.max(flightBounds.left, flightBounds.right));
    position.y = position.y
        .clamp(flightBounds.top, math.max(flightBounds.top, flightBounds.bottom));
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_swatted) return;
    _swatted = true;
    onSwat();
    removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final c = Offset(size.x / 2, size.y / 2);
    final flapAngle = math.sin(_wingPhase) * 0.42;

    // Subtle soft danger halo so moving fly reads clearly against wood/cream
    canvas.drawCircle(
      c,
      21,
      Paint()..color = GameColors.dangerRed.withValues(alpha: 0.14),
    );

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(_heading + math.pi / 2);

    // Left flapping translucent wing
    canvas.save();
    canvas.translate(-4, -2);
    canvas.rotate(-0.55 + flapAngle);
    canvas.drawOval(
      const Rect.fromLTWH(-12, -5, 13, 8),
      Paint()..color = Colors.white.withValues(alpha: 0.90),
    );
    canvas.drawOval(
      const Rect.fromLTWH(-12, -5, 13, 8),
      Paint()
        ..color = const Color(0xFF90A4AE)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
    canvas.restore();

    // Right flapping translucent wing
    canvas.save();
    canvas.translate(4, -2);
    canvas.rotate(0.55 - flapAngle);
    canvas.drawOval(
      const Rect.fromLTWH(-1, -5, 13, 8),
      Paint()..color = Colors.white.withValues(alpha: 0.90),
    );
    canvas.drawOval(
      const Rect.fromLTWH(-1, -5, 13, 8),
      Paint()
        ..color = const Color(0xFF90A4AE)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
    canvas.restore();

    // Fly abdomen + thorax
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 4), width: 10, height: 13),
      Paint()..color = const Color(0xFF263238),
    );
    canvas.drawCircle(
      const Offset(0, -4),
      4.5,
      Paint()..color = const Color(0xFF37474F),
    );

    // Twin red compound eyes facing direction of flight
    canvas.drawCircle(
      const Offset(-2.6, -7),
      1.8,
      Paint()..color = const Color(0xFFD32F2F),
    );
    canvas.drawCircle(
      const Offset(2.6, -7),
      1.8,
      Paint()..color = const Color(0xFFD32F2F),
    );

    canvas.restore();
  }
}
