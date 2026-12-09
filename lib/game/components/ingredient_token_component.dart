import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/food_asset_catalog.dart';
import '../../models/ingredient.dart';
import '../../utils/game_constants.dart';
import '../systems/food_sprite_cache.dart';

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

    drawFoodOrSprite(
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

    // Crisp illustrated food PNG or upgraded multi-layer vector glyph
    drawFoodOrSprite(
      canvas: canvas,
      center: Offset(cx, cy),
      radius: 29,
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

    drawFoodOrSprite(
      canvas: canvas,
      center: Offset(size.x / 2, size.y * 0.42),
      radius: 25,
      visualKey: visualKey,
      spoilageSign: spoilageSign,
    );

    _labelPainter.paint(
      canvas,
      Offset((size.x - _labelPainter.width) / 2, size.y - _labelPainter.height - 5),
    );
  }
}

/// Renders real bundled transparent food/container PNG sprite from
/// [FoodSpriteCache] when warmed up, or upgrades cleanly to multi-layer
/// CustomPainter glyph in headless unit tests.
void drawFoodOrSprite({
  required Canvas canvas,
  required Offset center,
  required double radius,
  required String visualKey,
  required SpoilageSign spoilageSign,
}) {
  final sprite = FoodSpriteCache.instance.getSprite(
    visualKey,
    spoilageSign: spoilageSign,
  );
  if (sprite != null) {
    final side = radius * 2.35;
    sprite.render(
      canvas,
      position: Vector2(center.dx, center.dy),
      size: Vector2.all(side),
      anchor: Anchor.center,
    );
    if (FoodAssetCatalog.needsSpoilageOverlay(visualKey, spoilageSign)) {
      drawSpoilageEffectOverlay(
        canvas: canvas,
        center: center,
        radius: radius,
        spoilageSign: spoilageSign,
      );
    }
    return;
  }

  drawCartoonFoodGlyph(
    canvas: canvas,
    center: center,
    radius: radius,
    visualKey: visualKey,
    spoilageSign: spoilageSign,
  );
}

/// Shared canvas drawing helper for multi-layer cartoon food tokens inside Flame.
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

    case 'soybean':
      // Carved warm wooden bowl overflowing with plump shaded cream-gold soybeans
      final bowlRect = Rect.fromCenter(
        center: center + Offset(0, radius * 0.20),
        width: radius * 1.65,
        height: radius * 0.96,
      );
      canvas.drawOval(
        bowlRect.shift(Offset(0, radius * 0.14)),
        Paint()..color = Colors.black.withValues(alpha: 0.15),
      );
      canvas.drawOval(bowlRect, Paint()..color = const Color(0xFFA16B3E));
      canvas.drawOval(bowlRect, outline);
      const offsets = [
        Offset(-0.42, -0.10),
        Offset(-0.14, -0.18),
        Offset(0.16, -0.16),
        Offset(0.42, -0.06),
        Offset(-0.30, 0.08),
        Offset(0.00, 0.04),
        Offset(0.28, 0.10),
        Offset(-0.16, 0.22),
        Offset(0.14, 0.22),
      ];
      final beanFill = Paint()..color = const Color(0xFFF3D58D);
      final beanHilite = Paint()..color = const Color(0xFFFFF8DC);
      final beanHilum = Paint()..color = const Color(0xFF6D4C41);
      for (final o in offsets) {
        final c = center + Offset(o.dx * radius, o.dy * radius);
        canvas.drawOval(
          Rect.fromCenter(center: c, width: radius * 0.34, height: radius * 0.26),
          beanFill,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: c - Offset(radius * 0.04, radius * 0.04),
            width: radius * 0.12,
            height: radius * 0.08,
          ),
          beanHilite,
        );
        canvas.drawCircle(c + Offset(radius * 0.04, radius * 0.02), 1.3, beanHilum);
      }
      break;

    case 'ginger':
      final rootColor = Paint()..color = const Color(0xFFE9C789);
      final tipColor = Paint()..color = const Color(0xFFF48FB1);
      for (final lobes in [
        Rect.fromCenter(center: center, width: radius * 1.15, height: radius * 0.64),
        Rect.fromCenter(
          center: center + Offset(-radius * 0.42, -radius * 0.24),
          width: radius * 0.56,
          height: radius * 0.46,
        ),
        Rect.fromCenter(
          center: center + Offset(radius * 0.46, -radius * 0.18),
          width: radius * 0.58,
          height: radius * 0.44,
        ),
      ]) {
        canvas.drawOval(lobes, rootColor);
        canvas.drawOval(lobes, outline);
      }
      canvas.drawCircle(
        center + Offset(-radius * 0.55, -radius * 0.38),
        radius * 0.14,
        tipColor,
      );
      canvas.drawCircle(
        center + Offset(radius * 0.58, -radius * 0.30),
        radius * 0.13,
        tipColor,
      );
      break;

    case 'milk':
      final bottle = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center + Offset(0, radius * 0.08),
          width: radius * 0.92,
          height: radius * 1.48,
        ),
        const Radius.circular(10),
      );
      canvas.drawRRect(bottle, Paint()..color = const Color(0xFFFAFAFA));
      canvas.drawRRect(bottle, outline);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: center - Offset(0, radius * 0.72),
            width: radius * 0.58,
            height: radius * 0.26,
          ),
          const Radius.circular(4),
        ),
        Paint()..color = GameColors.cleanTeal,
      );
      break;

    default:
      final color = visualKey == 'tomato'
          ? (spoilageSign != SpoilageSign.none
              ? const Color(0xFFC65D57)
              : const Color(0xFFEF5350))
          : const Color(0xFF81C784);
      canvas.drawCircle(center, radius * 0.68, Paint()..color = color);
      canvas.drawCircle(center, radius * 0.68, outline);
  }

  // Distinct spoilage visual cues
  drawSpoilageEffectOverlay(
    canvas: canvas,
    center: center,
    radius: radius,
    spoilageSign: spoilageSign,
  );
}

/// Renders explicit spoilage symptoms (mold fuzz, stink waves, slime bubbles,
/// or container gas bulge) over vector or PNG food icons when needed.
void drawSpoilageEffectOverlay({
  required Canvas canvas,
  required Offset center,
  required double radius,
  required SpoilageSign spoilageSign,
}) {
  if (spoilageSign == SpoilageSign.none) return;
  if (spoilageSign == SpoilageSign.mold) {
    final moldDark = Paint()..color = const Color(0xFF263B23);
    final moldFuzz = Paint()..color = Colors.white.withValues(alpha: 0.88);
    final thread = Paint()
      ..color = Colors.white.withValues(alpha: 0.72)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center + Offset(-7, -3), 4.6, moldDark);
    canvas.drawCircle(center + Offset(8, 3), 5.2, moldDark);
    canvas.drawCircle(center + Offset(-1, 6), 3.8, moldFuzz);
    canvas.drawCircle(center + Offset(7, -6), 3.0, moldFuzz);
    canvas.drawLine(center + const Offset(-10, -5), center + const Offset(-4, -1), thread);
    canvas.drawLine(center + const Offset(5, 1), center + const Offset(11, 5), thread);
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
