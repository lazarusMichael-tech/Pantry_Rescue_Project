import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/ingredient.dart';
import '../../models/level.dart';
import '../../utils/game_constants.dart';
import '../systems/food_sprite_cache.dart';
import '../systems/gameplay_controller.dart';
import 'ingredient_token_component.dart';

/// Shared multi-layer 2D cartoon renderer for Level 7 packaging containers.
/// Prefers bundled realistic-illustrated PNG sprites from [FoodSpriteCache]
/// and falls back cleanly to crisp multi-layer vector drawing in unit tests.
void drawCartoonContainerGlyph({
  required Canvas canvas,
  required Rect rect,
  required String visualKey,
  bool isHighlighted = false,
  double sealProgress = 0.0,
  String? containedFoodVisualKey,
}) {
  final sprite = FoodSpriteCache.instance.getSprite(visualKey);
  if (sprite != null) {
    final squeezeX = (visualKey == 'vacuum_pouch' || visualKey == 'pouch_good')
        ? sealProgress * 5.0
        : 0.0;
    final drawRect = Rect.fromLTRB(
      rect.left + squeezeX,
      rect.top,
      rect.right - squeezeX,
      rect.bottom,
    );
    sprite.render(
      canvas,
      position: Vector2(drawRect.left, drawRect.top),
      size: Vector2(drawRect.width, drawRect.height),
    );
    if (containedFoodVisualKey != null) {
      final foodSprite =
          FoodSpriteCache.instance.getSprite(containedFoodVisualKey);
      final foodCenter = rect.center + const Offset(0, 6);
      final foodSide = math.min(rect.width, rect.height) * 0.42;
      if (foodSprite != null) {
        canvas.saveLayer(
          Rect.fromCenter(center: foodCenter, width: foodSide, height: foodSide),
          Paint()..color = Colors.white.withValues(alpha: 0.88),
        );
        foodSprite.render(
          canvas,
          position: Vector2(foodCenter.dx, foodCenter.dy),
          size: Vector2.all(foodSide),
          anchor: Anchor.center,
        );
        canvas.restore();
      } else {
        drawCartoonFoodGlyph(
          canvas: canvas,
          center: foodCenter,
          radius: foodSide * 0.5,
          visualKey: containedFoodVisualKey,
          spoilageSign: SpoilageSign.none,
        );
      }
    }
    if (sealProgress > 0.15) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(drawRect.deflate(3), const Radius.circular(12)),
        Paint()
          ..color = GameColors.greenPrimary.withValues(alpha: 0.25 + sealProgress * 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0,
      );
    }
    return;
  }

  final outline = Paint()
    ..color = isHighlighted ? GameColors.orangePrimary : GameColors.woodBrown
    ..style = PaintingStyle.stroke
    ..strokeWidth = isHighlighted ? 3.0 : 2.2;

  switch (visualKey) {
    case 'vacuum_pouch':
    case 'pouch_good':
      // Vacuum pouch squeezes tight during seal animation
      final squeezeX = sealProgress * 4.0;
      final body = RRect.fromRectAndRadius(
        Rect.fromLTRB(
          rect.left + 8 + squeezeX,
          rect.top + 8,
          rect.right - 8 - squeezeX,
          rect.bottom - 4,
        ),
        const Radius.circular(10),
      );
      canvas.drawRRect(
        body.shift(const Offset(0, 3)),
        Paint()..color = Colors.black.withValues(alpha: 0.14),
      );
      canvas.drawRRect(body, Paint()..color = const Color(0xFFE0F2F1));

      if (containedFoodVisualKey != null) {
        drawCartoonFoodGlyph(
          canvas: canvas,
          center: rect.center + const Offset(0, 6),
          radius: math.min(rect.width, rect.height) * 0.22,
          visualKey: containedFoodVisualKey,
          spoilageSign: SpoilageSign.none,
        );
      }

      // Inner translucent highlight sheen
      canvas.drawRRect(
        body,
        Paint()..color = const Color(0xFFB2DFDB).withValues(alpha: 0.24),
      );
      canvas.drawRRect(body, outline);

      // Heat-seal crimp strip descending/glowing at top edge
      final crimpTop = rect.top + 10 + sealProgress * 4;
      final crimpRect = RRect.fromRectAndRadius(
        Rect.fromLTRB(
          body.left + 4,
          crimpTop,
          body.right - 4,
          crimpTop + 10,
        ),
        const Radius.circular(3),
      );
      canvas.drawRRect(
        crimpRect,
        Paint()
          ..color = sealProgress > 0.2
              ? GameColors.greenPrimary
              : GameColors.cleanTeal,
      );
      break;

    case 'sterile_jar':
    case 'pickle_jar':
      final jarBody = RRect.fromRectAndRadius(
        Rect.fromLTRB(rect.left + 12, rect.top + 18, rect.right - 12, rect.bottom - 4),
        const Radius.circular(16),
      );
      canvas.drawRRect(
        jarBody.shift(const Offset(0, 3)),
        Paint()..color = Colors.black.withValues(alpha: 0.14),
      );
      canvas.drawRRect(jarBody, Paint()..color = const Color(0xFFE3F2FD));

      if (containedFoodVisualKey != null) {
        drawCartoonFoodGlyph(
          canvas: canvas,
          center: rect.center + const Offset(0, 8),
          radius: math.min(rect.width, rect.height) * 0.22,
          visualKey: containedFoodVisualKey,
          spoilageSign: SpoilageSign.none,
        );
      }

      // Glass brine tint + specular streak
      canvas.drawRRect(
        jarBody,
        Paint()..color = const Color(0xFF90CAF9).withValues(alpha: 0.22),
      );
      canvas.drawRRect(jarBody, outline);
      canvas.drawLine(
        Offset(jarBody.left + 8, jarBody.top + 12),
        Offset(jarBody.left + 8, jarBody.bottom - 14),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.72)
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round,
      );

      // Screw lid descends and tightens during seal animation
      final lidOffset = (1.0 - sealProgress) * -8.0;
      final lidRect = RRect.fromRectAndRadius(
        Rect.fromLTRB(
          rect.left + 16,
          rect.top + 8 + lidOffset,
          rect.right - 16,
          rect.top + 22 + lidOffset,
        ),
        const Radius.circular(5),
      );
      canvas.drawRRect(
        lidRect,
        Paint()
          ..color = sealProgress > 0.3
              ? GameColors.greenPrimary
              : GameColors.orangeLight,
      );
      canvas.drawRRect(lidRect, outline);
      break;

    case 'open_basket':
    case 'sun_rack':
      final basket = Path()
        ..moveTo(rect.left + 8, rect.top + 22)
        ..lineTo(rect.right - 8, rect.top + 22)
        ..lineTo(rect.right - 16, rect.bottom - 6)
        ..lineTo(rect.left + 16, rect.bottom - 6)
        ..close();
      canvas.drawPath(basket, Paint()..color = const Color(0xFFD7A86E));
      canvas.drawPath(basket, outline);
      canvas.drawLine(
        Offset(rect.left + 12, rect.center.dy + 4),
        Offset(rect.right - 12, rect.center.dy + 4),
        outline,
      );
      break;

    case 'thin_paper':
      final bag = RRect.fromRectAndRadius(
        Rect.fromLTRB(rect.left + 12, rect.top + 10, rect.right - 12, rect.bottom - 4),
        const Radius.circular(5),
      );
      canvas.drawRRect(bag, Paint()..color = const Color(0xFFD7CCC8));
      canvas.drawRRect(bag, outline);
      // Crinkled open paper top
      canvas.drawLine(
        Offset(rect.left + 14, rect.top + 18),
        Offset(rect.right - 14, rect.top + 18),
        outline,
      );
      break;

    case 'loose_plastic':
      final plastic = RRect.fromRectAndRadius(
        Rect.fromLTRB(rect.left + 14, rect.top + 16, rect.right - 14, rect.bottom - 4),
        const Radius.circular(14),
      );
      canvas.drawRRect(
        plastic,
        Paint()..color = Colors.white.withValues(alpha: 0.72),
      );
      canvas.drawRRect(plastic, outline);
      // Loose bag ears
      canvas.drawOval(
        Rect.fromCenter(center: Offset(rect.center.dx - 7, rect.top + 11), width: 10, height: 12),
        Paint()..color = Colors.white.withValues(alpha: 0.75),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(rect.center.dx + 7, rect.top + 11), width: 10, height: 12),
        Paint()..color = Colors.white.withValues(alpha: 0.75),
      );
      break;

    case 'metal_tin':
      final tin = RRect.fromRectAndRadius(
        Rect.fromLTRB(rect.left + 14, rect.top + 12, rect.right - 14, rect.bottom - 4),
        const Radius.circular(4),
      );
      canvas.drawRRect(tin, Paint()..color = const Color(0xFFB0BEC5));
      canvas.drawRRect(tin, outline);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(rect.center.dx, rect.top + 12), width: rect.width - 28, height: 10),
        Paint()..color = const Color(0xFF90A4AE),
      );
      break;

    case 'open_bowl':
    default:
      final bowl = Path()
        ..moveTo(rect.left + 8, rect.top + 22)
        ..quadraticBezierTo(rect.center.dx, rect.bottom + 8, rect.right - 8, rect.top + 22)
        ..close();
      canvas.drawPath(bowl, Paint()..color = const Color(0xFFFFF3E0));
      canvas.drawPath(bowl, outline);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(rect.center.dx, rect.top + 22), width: rect.width - 16, height: 12),
        Paint()..color = const Color(0xFFFFE0B2),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(rect.center.dx, rect.top + 22), width: rect.width - 16, height: 12),
        outline,
      );
      break;
  }
}

/// Level 7 Stage 1: Container drop target (4 shuffled options, no spoiler hints).
class PackagingContainerDropComponent extends PositionComponent {
  PackagingContainerDropComponent({
    required this.option,
    required Vector2 position,
    required Vector2 size,
  }) : super(
          position: position,
          size: size,
          anchor: Anchor.center,
          priority: 4,
        ) {
    _labelPainter = TextPainter(
      text: TextSpan(
        text: option.labelTh,
        style: const TextStyle(
          color: GameColors.textDark,
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      maxLines: 2,
      ellipsis: '...',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.x - 8);
  }

  final PackagingOption option;
  bool isHighlighted = false;
  late final TextPainter _labelPainter;

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final card = RRect.fromRectAndRadius(size.toRect(), const Radius.circular(16));

    if (isHighlighted) {
      canvas.drawRRect(
        card.inflate(4),
        Paint()..color = GameColors.orangePrimary.withValues(alpha: 0.25),
      );
    }

    canvas.drawRRect(
      card,
      Paint()
        ..color = isHighlighted
            ? GameColors.yellowSoft
            : GameColors.creamCard.withValues(alpha: 0.94),
    );
    canvas.drawRRect(
      card,
      Paint()
        ..color = isHighlighted ? GameColors.orangePrimary : GameColors.woodLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = isHighlighted ? 3.0 : 1.8,
    );

    drawCartoonContainerGlyph(
      canvas: canvas,
      rect: Rect.fromCenter(
        center: Offset(w / 2, h * 0.37),
        width: 74,
        height: 62,
      ),
      visualKey: option.visualKey,
      isHighlighted: isHighlighted,
    );

    _labelPainter.paint(
      canvas,
      Offset((w - _labelPainter.width) / 2, h - _labelPainter.height - 6),
    );
  }
}

/// Level 7 Stage 1: Draggable food token dropped into one of the 4 containers.
class PackagingFoodTokenComponent extends PositionComponent with DragCallbacks {
  PackagingFoodTokenComponent({
    required this.visualKey,
    required this.foodNameTh,
    required this.homePosition,
    required this.onDragMove,
    required this.onDrop,
    this.playBounds,
  }) : super(
          position: homePosition.clone(),
          size: Vector2(96, 92),
          anchor: Anchor.center,
          priority: 15,
        ) {
    _namePainter = TextPainter(
      text: TextSpan(
        text: foodNameTh,
        style: const TextStyle(
          color: GameColors.textDark,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
  }

  final String visualKey;
  final String foodNameTh;
  final Vector2 homePosition;
  final void Function(Vector2 center) onDragMove;
  final void Function(Vector2 dropCenter) onDrop;
  final Rect? playBounds;

  late final TextPainter _namePainter;
  bool _dragging = false;
  bool _returningHome = false;
  double _bobPhase = 0.0;

  void returnHome() {
    _returningHome = true;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final safeDt = dt.clamp(0.0, 0.05);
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
    if (!_dragging) {
      _bobPhase += safeDt * 2.5;
    }
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    _returningHome = false;
    _dragging = true;
    priority = 30;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    position += event.localDelta;
    final bounds = playBounds;
    if (bounds != null) {
      position.x = position.x.clamp(bounds.left + 32, bounds.right - 32);
      position.y = position.y.clamp(bounds.top + 32, bounds.bottom - 32);
    }
    onDragMove(position.clone());
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    _dragging = false;
    priority = 15;
    onDrop(position.clone());
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    _dragging = false;
    priority = 15;
    returnHome();
  }

  @override
  void render(Canvas canvas) {
    final bob = (_dragging || _returningHome) ? 0.0 : math.sin(_bobPhase) * 2.0;
    canvas.save();
    canvas.translate(size.x / 2, size.y * 0.42 + bob);
    if (_dragging) canvas.scale(1.12);
    canvas.translate(-size.x / 2, -(size.y * 0.42));

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x / 2, size.y * 0.62),
        width: 58,
        height: 16,
      ),
      Paint()..color = Colors.black.withValues(alpha: _dragging ? 0.24 : 0.14),
    );
    drawFoodOrSprite(
      canvas: canvas,
      center: Offset(size.x / 2, size.y * 0.38),
      radius: 30,
      visualKey: visualKey,
      spoilageSign: SpoilageSign.none,
    );
    canvas.restore();

    final pillW = (_namePainter.width + 16).clamp(72.0, 150.0);
    final pillRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.x / 2, size.y - 12),
        width: pillW,
        height: 20,
      ),
      const Radius.circular(10),
    );
    canvas.drawRRect(pillRect, Paint()..color = GameColors.creamCard);
    canvas.drawRRect(
      pillRect,
      Paint()
        ..color = GameColors.orangePrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    _namePainter.paint(
      canvas,
      Offset((size.x - _namePainter.width) / 2, size.y - 19),
    );
  }
}

/// Level 7 Stage 2: Zoomed-in central container onto which the player manually
/// drags & places non-overlapping label stickers before triggering the seal animation.
class LargePackagingContainerComponent extends PositionComponent {
  LargePackagingContainerComponent({
    required this.controller,
    required this.containerVisualKey,
    required this.foodVisualKey,
    required Vector2 position,
    required Vector2 size,
  }) : super(
          position: position,
          size: size,
          anchor: Anchor.center,
          priority: 5,
        ) {
    _guidePainter = TextPainter(
      text: const TextSpan(
        text: 'ลากป้าย 2 แผ่นมาแปะที่นี่ (ห้ามทับกัน)',
        style: TextStyle(
          color: GameColors.woodBrown,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();

    _sealedPainter = TextPainter(
      text: const TextSpan(
        text: 'SEALED ✓',
        style: TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
  }

  final GameplayController controller;
  final String containerVisualKey;
  final String foodVisualKey;
  late final TextPainter _guidePainter;
  late final TextPainter _sealedPainter;
  double _sealProgress = 0.0;

  /// Surface rectangle in game coordinates where both stickers must fit.
  Rect get surfaceRectInGame {
    final topLeft = position - size / 2;
    return Rect.fromLTRB(
      topLeft.x + 12,
      topLeft.y + 22,
      topLeft.x + size.x - 12,
      topLeft.y + size.y - 10,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (controller.packagingStage == PackagingStage.sealingAnimation) {
      _sealProgress = (_sealProgress + dt * 1.65).clamp(0.0, 1.0);
    } else {
      _sealProgress = 0.0;
    }
  }

  @override
  void render(Canvas canvas) {
    drawCartoonContainerGlyph(
      canvas: canvas,
      rect: size.toRect(),
      visualKey: containerVisualKey,
      isHighlighted: controller.canSealCurrentPackage,
      sealProgress: _sealProgress,
      containedFoodVisualKey: foodVisualKey,
    );

    // Subtle printable label area guide frame
    final localSurface = Rect.fromLTRB(12, 22, size.x - 12, size.y - 10);
    canvas.drawRRect(
      RRect.fromRectAndRadius(localSurface, const Radius.circular(10)),
      Paint()
        ..color = (controller.labelsOverlapping
                ? GameColors.dangerRed
                : GameColors.cleanTeal)
            .withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    if (controller.packagingStage != PackagingStage.sealingAnimation &&
        !controller.canSealCurrentPackage) {
      _guidePainter.paint(
        canvas,
        Offset((size.x - _guidePainter.width) / 2, size.y - 26),
      );
    }

    // Green SEALED stamp overlay during seal animation
    if (_sealProgress > 0.25) {
      final stampRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.x / 2, 16),
          width: 78,
          height: 22,
        ),
        const Radius.circular(11),
      );
      canvas.drawRRect(stampRect, Paint()..color = GameColors.greenPrimary);
      _sealedPainter.paint(
        canvas,
        Offset((size.x - _sealedPainter.width) / 2, 9),
      );
    }
  }
}

/// Draggable adhesive sticker ([ชื่ออาหาร] / [วันที่ผลิต]) for Level 7 Stage 2.
class DraggableLabelStickerComponent extends PositionComponent
    with DragCallbacks {
  DraggableLabelStickerComponent({
    required this.fieldKey,
    required this.displayText,
    required Vector2 position,
    required this.onMoved,
    this.playBounds,
    this.lockedCheck,
  }) : super(
          position: position.clone(),
          size: Vector2(82, 32),
          anchor: Anchor.center,
          priority: 25,
        ) {
    _textPainter = TextPainter(
      text: TextSpan(
        text: displayText,
        style: const TextStyle(
          color: GameColors.textDark,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.x - 12);
  }

  final String fieldKey;
  final String displayText;
  final void Function({required bool isFinalDrop}) onMoved;
  final Rect? playBounds;
  final bool Function()? lockedCheck;

  late final TextPainter _textPainter;
  bool _dragging = false;
  bool isInsideContainer = false;
  bool isOverlapping = false;

  Rect get stickerRectInGame {
    return Rect.fromCenter(
      center: Offset(position.x, position.y),
      width: size.x,
      height: size.y,
    );
  }

  @override
  void onDragStart(DragStartEvent event) {
    if (lockedCheck?.call() ?? false) return;
    super.onDragStart(event);
    _dragging = true;
    priority = 35;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (!_dragging) return;
    position += event.localDelta;
    final bounds = playBounds;
    if (bounds != null) {
      position.x =
          position.x.clamp(bounds.left + size.x * 0.5, bounds.right - size.x * 0.5);
      position.y =
          position.y.clamp(bounds.top + size.y * 0.5, bounds.bottom - size.y * 0.5);
    }
    onMoved(isFinalDrop: false);
  }

  @override
  void onDragEnd(DragEndEvent event) {
    if (!_dragging) return;
    super.onDragEnd(event);
    _dragging = false;
    priority = 25;
    onMoved(isFinalDrop: true);
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    _dragging = false;
    priority = 25;
    onMoved(isFinalDrop: false);
  }

  @override
  void render(Canvas canvas) {
    final rect = size.toRect();
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(8));

    canvas.drawRRect(
      rrect.shift(Offset(0, _dragging ? 5 : 2)),
      Paint()..color = Colors.black.withValues(alpha: _dragging ? 0.25 : 0.16),
    );

    Color bg = GameColors.yellowSoft;
    Color border = GameColors.orangePrimary;
    if (isOverlapping) {
      bg = const Color(0xFFFFEBEE);
      border = GameColors.dangerRed;
    } else if (isInsideContainer) {
      bg = GameColors.greenSoft;
      border = GameColors.greenPrimary;
    }

    canvas.drawRRect(rrect, Paint()..color = bg);
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = (_dragging || isOverlapping) ? 2.6 : 1.8,
    );

    // Subtle folded sticker peel corner on top-right
    final peel = Path()
      ..moveTo(size.x - 10, 0)
      ..lineTo(size.x, 10)
      ..lineTo(size.x - 10, 10)
      ..close();
    canvas.drawPath(peel, Paint()..color = border.withValues(alpha: 0.35));

    _textPainter.paint(
      canvas,
      Offset(
        (size.x - _textPainter.width) / 2,
        (size.y - _textPainter.height) / 2,
      ),
    );
  }
}
