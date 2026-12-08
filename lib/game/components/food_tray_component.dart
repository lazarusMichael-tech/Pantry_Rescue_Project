import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils/game_constants.dart';

/// 2D Cartoon kitchen serving tray resting on the countertop.
/// Holds ingredients for inspection and drag-and-drop sorting.
class FoodTrayComponent extends PositionComponent {
  FoodTrayComponent({
    required Vector2 position,
    required Vector2 size,
    this.captionTh = 'ถาดวัตถุดิบ (แตะเพื่อสังเกต • ลากไปวางเพื่อคัดเลือก)',
  }) : super(
          position: position,
          size: size,
          anchor: Anchor.center,
          priority: 1,
        ) {
    _captionPainter = TextPainter(
      text: TextSpan(
        text: captionTh,
        style: const TextStyle(
          color: GameColors.woodBrown,
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.x - 24);
  }

  final String captionTh;
  late final TextPainter _captionPainter;

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final outerRect = Rect.fromLTWH(0, 0, w, h);
    final outerRRect = RRect.fromRectAndRadius(outerRect, const Radius.circular(24));

    // Soft countertop shadow under tray
    canvas.drawRRect(
      outerRRect.shift(const Offset(0, 6)),
      Paint()..color = Colors.black.withValues(alpha: 0.18),
    );

    // Left and right tray handles
    final handlePaint = Paint()..color = GameColors.woodBrown;
    final leftHandle = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(-4, h * 0.48), width: 14, height: 34),
      const Radius.circular(7),
    );
    final rightHandle = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w + 4, h * 0.48), width: 14, height: 34),
      const Radius.circular(7),
    );
    canvas.drawRRect(leftHandle, handlePaint);
    canvas.drawRRect(rightHandle, handlePaint);

    // Outer wooden tray rim
    canvas.drawRRect(outerRRect, Paint()..color = const Color(0xFFD7A86E));
    canvas.drawRRect(
      outerRRect,
      Paint()
        ..color = GameColors.woodBrown
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Inner recessed tray mat (warm cream-ivory)
    final innerRect = Rect.fromLTWH(10, 10, w - 20, h - 22);
    final innerRRect = RRect.fromRectAndRadius(innerRect, const Radius.circular(16));
    canvas.drawRRect(innerRRect, Paint()..color = const Color(0xFFFFFBF2));
    canvas.drawRRect(
      innerRRect,
      Paint()
        ..color = const Color(0xFFBC8A5F).withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // Subtle cartoon sheen across upper-left inner corner
    final sheenPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(22, 18),
      Offset(w * 0.34, 18),
      sheenPaint,
    );

    // Bottom tray rim caption
    _captionPainter.paint(
      canvas,
      Offset((w - _captionPainter.width) / 2, h - _captionPainter.height - 4),
    );
  }
}
