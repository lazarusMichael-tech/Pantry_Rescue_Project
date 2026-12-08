import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/ingredient.dart';
import '../../utils/game_constants.dart';

/// Draggable & tappable 2D cartoon food token on the kitchen canvas.
/// Supports Tap (inspect clue), Drag & Drop, optional [pureShapeStyle] without
/// card boxes, and optional [freeSlidePhysics] with inertia sliding and 4-edge
/// boundary clamping/bouncing (never snaps back to center on missed drops).
class IngredientTokenComponent extends PositionComponent
    with TapCallbacks, DragCallbacks {
  IngredientTokenComponent({
    required this.tokenId,
    required this.labelTh,
    required this.visualKey,
    required this.spoilageSign,
    required this.homePosition,
    required this.onTapToken,
    required this.onDropToken,
    this.onDragMove,
    this.onSlideCheckZone,
    this.onTrayStyle = true,
    this.pureShapeStyle = false,
    this.freeSlidePhysics = false,
    this.playBounds,
    Vector2? tokenSize,
  }) : super(
          position: homePosition.clone(),
          size: tokenSize ?? Vector2(86, 86),
          anchor: Anchor.center,
          priority: 5,
        ) {
    _labelPainter = TextPainter(
      text: TextSpan(
        text: labelTh,
        style: const TextStyle(
          color: GameColors.textDark,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      textAlign: TextAlign.center,
      maxLines: 2,
      ellipsis: '...',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.x - 6);
  }

  final String tokenId;
  final String labelTh;
  final String visualKey;
  final SpoilageSign spoilageSign;
  final Vector2 homePosition;
  final void Function(String tokenId) onTapToken;
  final void Function(String tokenId, Vector2 dropCenter) onDropToken;
  final void Function(Vector2 dragCenter)? onDragMove;
  final void Function(String tokenId, Vector2 slideCenter)? onSlideCheckZone;
  final bool onTrayStyle;
  final bool pureShapeStyle;
  final bool freeSlidePhysics;
  final Rect? playBounds;

  late final TextPainter _labelPainter;
  bool _dragging = false;
  bool _returningHome = false;
  double _bobPhase = 0;

  // Inertia & slide state (used when freeSlidePhysics == true)
  final Vector2 _velocity = Vector2.zero();
  final Vector2 _recentVel = Vector2.zero();
  double _dragIdleTime = 0.0;
  double _lastDragSampleDt = 0.016;

  static const double maxSlideSpeed = 850.0;

  Vector2 get velocity => _velocity.clone();
  bool get isSliding => freeSlidePhysics && _velocity.length2 > 1.0;

  /// Applies an explicit release velocity for slide physics & unit tests.
  void applyReleaseVelocity(Vector2 vel) {
    if (!freeSlidePhysics) return;
    _returningHome = false;
    _velocity.setFrom(vel);
    if (_velocity.length > maxSlideSpeed) {
      _velocity.scaleTo(maxSlideSpeed);
    }
  }

  /// Gently pushes the token out of an invalid drop zone without returning home.
  void bounceAwayFrom(Vector2 obstacleCenter, {double speed = 260.0}) {
    if (!freeSlidePhysics) {
      returnHome();
      return;
    }
    _returningHome = false;
    final dir = position - obstacleCenter;
    if (dir.length2 < 1.0) {
      dir.setValues(homePosition.x - obstacleCenter.x, 0.0);
    }
    if (dir.length2 < 1.0) {
      dir.setValues(1.0, 0.0);
    }
    dir.normalize();
    _velocity.setFrom(dir * speed);
    position += dir * 18.0;
    _clampInsideBounds(bounceVelocity: false);
  }

  @override
  void update(double dt) {
    super.update(dt);
    final safeDt = dt.clamp(0.0, 0.05);

    if (_dragging) {
      _dragIdleTime += safeDt;
      _lastDragSampleDt = (_lastDragSampleDt + safeDt).clamp(0.008, 0.05);
      // Decay recent drag velocity quickly if finger holds still before release
      if (_dragIdleTime > 0.08) {
        _recentVel.scale(0.5);
      }
      return;
    }

    if (freeSlidePhysics && _velocity.length2 > 1.0) {
      position += _velocity * safeDt;
      _velocity.scale(math.exp(-4.8 * safeDt));
      _clampInsideBounds(bounceVelocity: true);
      onDragMove?.call(position.clone());
      onSlideCheckZone?.call(tokenId, position.clone());
      if (_velocity.length < 12.0) {
        _velocity.setZero();
        onDragMove?.call(position.clone());
      }
      return;
    }

    if (_returningHome) {
      final delta = homePosition - position;
      if (delta.length < 2.0) {
        position.setFrom(homePosition);
        _returningHome = false;
      } else {
        position += delta * (safeDt * 14).clamp(0.0, 1.0);
      }
      return;
    }

    _bobPhase += safeDt * 2.6;
  }

  void _clampInsideBounds({required bool bounceVelocity}) {
    final bounds = playBounds;
    if (bounds == null) return;
    final halfW = size.x * 0.42;
    final halfH = size.y * 0.42;
    final minX = math.min(bounds.center.dx, bounds.left + halfW);
    final maxX = math.max(bounds.center.dx, bounds.right - halfW);
    final minY = math.min(bounds.center.dy, bounds.top + halfH);
    final maxY = math.max(bounds.center.dy, bounds.bottom - halfH);

    if (position.x < minX) {
      position.x = minX;
      if (bounceVelocity) _velocity.x = _velocity.x.abs() * 0.42;
    } else if (position.x > maxX) {
      position.x = maxX;
      if (bounceVelocity) _velocity.x = -_velocity.x.abs() * 0.42;
    }

    if (position.y < minY) {
      position.y = minY;
      if (bounceVelocity) _velocity.y = _velocity.y.abs() * 0.42;
    } else if (position.y > maxY) {
      position.y = maxY;
      if (bounceVelocity) _velocity.y = -_velocity.y.abs() * 0.42;
    }
  }

  @override
  void onTapUp(TapUpEvent event) {
    if (!_dragging) {
      onTapToken(tokenId);
    }
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    _returningHome = false;
    _velocity.setZero();
    _recentVel.setZero();
    _dragIdleTime = 0.0;
    _lastDragSampleDt = 0.016;
    _dragging = true;
    priority = 25;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    final delta = event.localDelta;
    position += delta;
    _clampInsideBounds(bounceVelocity: false);

    final dtStep = _lastDragSampleDt.clamp(0.008, 0.05);
    final instVel = delta / dtStep;
    _recentVel
      ..scale(0.35)
      ..addScaled(instVel, 0.65);
    if (_recentVel.length > maxSlideSpeed) {
      _recentVel.scaleTo(maxSlideSpeed);
    }
    _dragIdleTime = 0.0;
    _lastDragSampleDt = 0.001;

    onDragMove?.call(position.clone());
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    _dragging = false;
    priority = 5;
    if (freeSlidePhysics) {
      applyReleaseVelocity(_recentVel);
    }
    onDropToken(tokenId, position.clone());
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    _dragging = false;
    priority = 5;
    if (freeSlidePhysics) {
      _velocity.setZero();
      _clampInsideBounds(bounceVelocity: false);
    } else {
      returnHome();
    }
  }

  void returnHome() {
    if (freeSlidePhysics) return;
    _returningHome = true;
  }

  void snapHome() {
    _returningHome = false;
    _velocity.setZero();
    position.setFrom(homePosition);
  }

  @override
  void render(Canvas canvas) {
    final bobOffset =
        (_dragging || _returningHome || isSliding) ? 0.0 : math.sin(_bobPhase) * 1.8;
    canvas.save();
    final centerPt = Offset(size.x / 2, size.y / 2);
    canvas.translate(centerPt.dx, centerPt.dy + bobOffset);
    if (_dragging) {
      canvas.scale(1.12);
    }
    canvas.translate(-centerPt.dx, -centerPt.dy);

    if (pureShapeStyle) {
      _renderPureFoodShape(canvas);
    } else if (onTrayStyle) {
      _renderTrayFood(canvas);
    } else {
      _renderCardFood(canvas);
    }

    canvas.restore();
  }

  void _renderPureFoodShape(Canvas canvas) {
    final cx = size.x / 2;
    final cy = size.y / 2;
    final radius = math.min(size.x, size.y) * 0.37;

    // Soft contact shadow directly under the food/container shape (no card box)
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + radius * 0.72 + (_dragging ? 7 : 2)),
        width: radius * 1.45,
        height: radius * 0.42,
      ),
      Paint()..color = Colors.black.withValues(alpha: _dragging ? 0.24 : 0.16),
    );

    drawCartoonFoodGlyph(
      canvas: canvas,
      center: Offset(cx, cy),
      radius: radius,
      visualKey: visualKey,
      spoilageSign: spoilageSign,
    );
  }

  void _renderTrayFood(Canvas canvas) {
    final cx = size.x / 2;
    final cy = size.y * 0.40;

    // Subtle round plate shadow under food item on tray
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + (_dragging ? 20 : 14)),
        width: 56,
        height: 18,
      ),
      Paint()
        ..color = Colors.black.withValues(alpha: _dragging ? 0.24 : 0.14),
    );

    // Crisp cartoon food item without color-spoiling border hints
    drawCartoonFoodGlyph(
      canvas: canvas,
      center: Offset(cx, cy),
      radius: 27,
      visualKey: visualKey,
      spoilageSign: spoilageSign,
    );

    // Uniform neutral label pill underneath
    final pillWidth = (_labelPainter.width + 12).clamp(48.0, size.x + 6);
    final pillRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, size.y - _labelPainter.height / 2 - 4),
        width: pillWidth,
        height: _labelPainter.height + 5,
      ),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      pillRect,
      Paint()..color = GameColors.creamCard.withValues(alpha: 0.94),
    );
    canvas.drawRRect(
      pillRect,
      Paint()
        ..color = _dragging ? GameColors.orangePrimary : GameColors.woodWarm
        ..style = PaintingStyle.stroke
        ..strokeWidth = _dragging ? 2.0 : 1.2,
    );
    _labelPainter.paint(
      canvas,
      Offset(cx - _labelPainter.width / 2, size.y - _labelPainter.height - 4),
    );
  }

  void _renderCardFood(Canvas canvas) {
    final rect = size.toRect();
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(18));

    canvas.drawRRect(
      rrect.shift(Offset(0, _dragging ? 7 : 4)),
      Paint()..color = Colors.black.withValues(alpha: 0.16),
    );

    canvas.drawRRect(rrect, Paint()..color = GameColors.creamCard);
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = _dragging ? GameColors.orangePrimary : GameColors.woodLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = _dragging ? 3.0 : 2.0,
    );

    drawCartoonFoodGlyph(
      canvas: canvas,
      center: Offset(size.x / 2, size.y * 0.42),
      radius: 23,
      visualKey: visualKey,
      spoilageSign: spoilageSign,
    );

    _labelPainter.paint(
      canvas,
      Offset((size.x - _labelPainter.width) / 2, size.y - _labelPainter.height - 5),
    );
  }
}

/// Shared canvas drawing helper for cartoon food tokens inside Flame.
void drawCartoonFoodGlyph({
  required Canvas canvas,
  required Offset center,
  required double radius,
  required String visualKey,
  required SpoilageSign spoilageSign,
}) {
  final outline = Paint()
    ..color = GameColors.woodBrown
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;

  switch (visualKey) {
    case 'banana':
    case 'banana_ripe':
      final color = spoilageSign != SpoilageSign.none
          ? const Color(0xFFD4BA4E)
          : (visualKey == 'banana_ripe'
              ? const Color(0xFFFFB300)
              : const Color(0xFFFFEB3B));
      final path = Path()
        ..moveTo(center.dx - radius * 0.75, center.dy + radius * 0.1)
        ..quadraticBezierTo(
          center.dx,
          center.dy + radius * 0.9,
          center.dx + radius * 0.8,
          center.dy - radius * 0.35,
        )
        ..quadraticBezierTo(
          center.dx + radius * 0.1,
          center.dy + radius * 0.25,
          center.dx - radius * 0.75,
          center.dy + radius * 0.1,
        )
        ..close();
      canvas.drawPath(path, Paint()..color = color);
      canvas.drawPath(path, outline);
      break;

    case 'mango':
    case 'mango_ripe':
      final color = visualKey == 'mango_ripe'
          ? const Color(0xFFFF8F00)
          : const Color(0xFFFFCA28);
      final rect = Rect.fromCenter(
        center: center,
        width: radius * 1.45,
        height: radius * 1.15,
      );
      canvas.drawOval(rect, Paint()..color = color);
      canvas.drawOval(rect, outline);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(center.dx + radius * 0.35, center.dy - radius * 0.55),
          width: radius * 0.55,
          height: radius * 0.28,
        ),
        Paint()..color = GameColors.greenLight,
      );
      break;

    case 'fish':
      final bodyColor = spoilageSign != SpoilageSign.none
          ? const Color(0xFF90A4AE)
          : const Color(0xFF81D4FA);
      final body = Rect.fromCenter(
        center: Offset(center.dx - 2, center.dy),
        width: radius * 1.35,
        height: radius * 0.85,
      );
      final tail = Path()
        ..moveTo(center.dx + radius * 0.55, center.dy)
        ..lineTo(center.dx + radius * 0.95, center.dy - radius * 0.42)
        ..lineTo(center.dx + radius * 0.95, center.dy + radius * 0.42)
        ..close();
      canvas.drawPath(tail, Paint()..color = bodyColor);
      canvas.drawOval(body, Paint()..color = bodyColor);
      canvas.drawOval(body, outline);
      if (spoilageSign == SpoilageSign.foulSmell) {
        // X-eye on spoiled fish
        final eyeC = Offset(center.dx - radius * 0.38, center.dy - 2);
        final xPaint = Paint()
          ..color = GameColors.dangerRed
          ..strokeWidth = 1.8;
        canvas.drawLine(eyeC + const Offset(-3, -3), eyeC + const Offset(3, 3), xPaint);
        canvas.drawLine(eyeC + const Offset(3, -3), eyeC + const Offset(-3, 3), xPaint);
      } else {
        canvas.drawCircle(
          Offset(center.dx - radius * 0.38, center.dy - 2),
          2.6,
          Paint()..color = GameColors.textDark,
        );
      }
      break;

    case 'chili':
      final path = Path()
        ..moveTo(center.dx - radius * 0.6, center.dy - radius * 0.4)
        ..quadraticBezierTo(
          center.dx + radius * 0.2,
          center.dy + radius * 0.85,
          center.dx + radius * 0.75,
          center.dy + radius * 0.1,
        )
        ..quadraticBezierTo(
          center.dx + radius * 0.15,
          center.dy + radius * 0.25,
          center.dx - radius * 0.6,
          center.dy - radius * 0.4,
        )
        ..close();
      canvas.drawPath(path, Paint()..color = const Color(0xFFE53935));
      canvas.drawPath(path, outline);
      break;

    case 'cucumber':
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: radius * 1.5,
          height: radius * 0.72,
        ),
        const Radius.circular(14),
      );
      canvas.drawRRect(rect, Paint()..color = const Color(0xFF66BB6A));
      canvas.drawRRect(rect, outline);
      // Subtle cucumber bump lines + highlight
      canvas.drawLine(
        Offset(center.dx - radius * 0.42, center.dy - radius * 0.14),
        Offset(center.dx + radius * 0.35, center.dy - radius * 0.14),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.45)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
      break;

    case 'leafy_green':
    case 'cabbage':
    case 'spider_flower':
      final leafBase = spoilageSign != SpoilageSign.none
          ? const Color(0xFF8D6E63)
          : (visualKey == 'cabbage'
              ? const Color(0xFF81C784)
              : const Color(0xFF4CAF50));
      final leafLight = spoilageSign != SpoilageSign.none
          ? const Color(0xFFD7CCC8)
          : const Color(0xFFA5D6A7);
      // Clustered leafy head / jar vegetables
      canvas.drawCircle(
        center + Offset(-radius * 0.28, -radius * 0.1),
        radius * 0.46,
        Paint()..color = leafBase,
      );
      canvas.drawCircle(
        center + Offset(radius * 0.28, -radius * 0.08),
        radius * 0.44,
        Paint()..color = leafBase,
      );
      canvas.drawCircle(
        center + Offset(0, radius * 0.12),
        radius * 0.56,
        Paint()..color = leafLight,
      );
      canvas.drawCircle(center + Offset(0, radius * 0.12), radius * 0.56, outline);
      break;

    case 'tomato':
      // Jam glass / ripe tomato silhouette
      final bodyColor = spoilageSign != SpoilageSign.none
          ? const Color(0xFFB75D57)
          : const Color(0xFFEF5350);
      canvas.drawCircle(
        center + Offset(0, radius * 0.06),
        radius * 0.68,
        Paint()..color = bodyColor,
      );
      canvas.drawCircle(
        center + Offset(0, radius * 0.06),
        radius * 0.68,
        outline,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(center.dx, center.dy - radius * 0.62),
          width: radius * 0.52,
          height: radius * 0.24,
        ),
        Paint()..color = const Color(0xFF43A047),
      );
      canvas.drawArc(
        Rect.fromCenter(center: center, width: radius * 0.9, height: radius * 0.9),
        math.pi * 1.1,
        0.9,
        false,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );
      break;

    case 'can_bulging':
    case 'can_good':
      final isBulging = visualKey == 'can_bulging';
      final canRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: isBulging ? radius * 1.50 : radius * 1.15,
          height: radius * 1.35,
        ),
        Radius.circular(isBulging ? 13 : 4),
      );
      canvas.drawRRect(
        canRect,
        Paint()
          ..color = isBulging ? const Color(0xFFFFCDD2) : const Color(0xFFCFD8DC),
      );
      canvas.drawRRect(canRect, outline);
      canvas.drawRect(
        Rect.fromCenter(
          center: center,
          width: isBulging ? radius * 1.38 : radius * 1.1,
          height: radius * 0.48,
        ),
        Paint()
          ..color = isBulging ? GameColors.dangerRed : GameColors.orangeLight,
      );
      break;

    case 'pouch_good':
      final pouch = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: radius * 1.25,
          height: radius * 1.45,
        ),
        const Radius.circular(6),
      );
      canvas.drawRRect(pouch, Paint()..color = const Color(0xFFE0F2F1));
      canvas.drawRRect(pouch, outline);
      canvas.drawRect(
        Rect.fromCenter(
          center: center,
          width: radius * 0.85,
          height: radius * 0.5,
        ),
        Paint()..color = GameColors.yellowLight,
      );
      break;

    default:
      final color = visualKey == 'tomato'
          ? (spoilageSign != SpoilageSign.none
              ? const Color(0xFFC65D57)
              : const Color(0xFFEF5350))
          : visualKey == 'milk'
              ? Colors.white
              : const Color(0xFF81C784);
      canvas.drawCircle(center, radius * 0.68, Paint()..color = color);
      canvas.drawCircle(center, radius * 0.68, outline);
  }

  // Distinct spoilage visual cues
  if (spoilageSign == SpoilageSign.mold) {
    final moldDark = Paint()..color = const Color(0xFF263B23);
    final moldFuzz = Paint()..color = Colors.white.withValues(alpha: 0.85);
    canvas.drawCircle(center + Offset(-7, -3), 4.4, moldDark);
    canvas.drawCircle(center + Offset(8, 3), 5.0, moldDark);
    canvas.drawCircle(center + Offset(-1, 6), 3.6, moldFuzz);
    canvas.drawCircle(center + Offset(7, -6), 2.8, moldFuzz);
  } else if (spoilageSign == SpoilageSign.foulSmell ||
      spoilageSign == SpoilageSign.discoloration) {
    final stinkPaint = Paint()
      ..color = const Color(0xFF7B1FA2)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
      Rect.fromCenter(
        center: center - Offset(5, radius * 0.82),
        width: 8,
        height: 11,
      ),
      0,
      math.pi,
      false,
      stinkPaint,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: center + Offset(6, -radius * 0.82),
        width: 8,
        height: 11,
      ),
      math.pi,
      math.pi,
      false,
      stinkPaint,
    );
  } else if (spoilageSign == SpoilageSign.slimyBrine ||
      spoilageSign == SpoilageSign.gasBubbles) {
    final bubblePaint = Paint()
      ..color = const Color(0xFF9CCC65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center + Offset(-7, -7), 4.2, bubblePaint);
    canvas.drawCircle(center + Offset(8, -5), 3.2, bubblePaint);
    canvas.drawCircle(center + Offset(4, 7), 4.6, bubblePaint);
  } else if (spoilageSign == SpoilageSign.bulgingContainer) {
    final alertPaint = Paint()
      ..color = GameColors.dangerRed
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
      Rect.fromCenter(center: center, width: radius * 1.9, height: radius * 1.6),
      -0.6,
      1.2,
      false,
      alertPaint,
    );
    canvas.drawArc(
      Rect.fromCenter(center: center, width: radius * 1.9, height: radius * 1.6),
      math.pi - 0.6,
      1.2,
      false,
      alertPaint,
    );
  }
}
