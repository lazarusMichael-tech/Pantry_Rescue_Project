import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils/game_constants.dart';

/// Visual icon style rendered inside [StationZoneComponent].
enum StationVisualStyle {
  cuttingBoard,
  safeSupplyTray,
  wasteBin,
}

/// Interactive 2D cartoon drop-target station rendered on the Flame kitchen counter
/// (cutting board, safe supply tray, or waste bin with lid).
class StationZoneComponent extends PositionComponent {
  StationZoneComponent({
    required this.zoneId,
    required this.labelTh,
    required this.accentColor,
    required this.isDangerZone,
    required Vector2 position,
    required Vector2 size,
    StationVisualStyle? visualStyle,
  })  : visualStyle = visualStyle ??
            (isDangerZone
                ? StationVisualStyle.wasteBin
                : StationVisualStyle.cuttingBoard),
        super(
          position: position,
          size: size,
          anchor: Anchor.center,
          priority: 2,
        ) {
    _labelPainter = TextPainter(
      text: TextSpan(
        text: labelTh,
        style: TextStyle(
          color: accentColor,
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.x - 10);
  }

  final String zoneId;
  final String labelTh;
  final Color accentColor;
  final bool isDangerZone;
  final StationVisualStyle visualStyle;
  bool isHighlighted = false;
  late final TextPainter _labelPainter;

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final rect = size.toRect();
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(18));

    // Glow halo when dragged token hovers over this zone
    if (isHighlighted) {
      canvas.drawRRect(
        rrect.inflate(4),
        Paint()..color = accentColor.withValues(alpha: 0.24),
      );
    }

    // Soft zone base
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = isHighlighted
            ? accentColor.withValues(alpha: 0.22)
            : accentColor.withValues(alpha: 0.12),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = isHighlighted ? 3.5 : 2.0,
    );

    final cx = w / 2;
    switch (visualStyle) {
      case StationVisualStyle.wasteBin:
        _drawWasteBinIcon(canvas, cx, h * 0.36);
        break;
      case StationVisualStyle.safeSupplyTray:
        _drawSafeSupplyTrayIcon(canvas, cx, h * 0.36);
        break;
      case StationVisualStyle.cuttingBoard:
        _drawCuttingBoardIcon(canvas, cx, h * 0.36);
        break;
    }

    _labelPainter.paint(
      canvas,
      Offset((w - _labelPainter.width) / 2, h * 0.62),
    );
  }

  void _drawCuttingBoardIcon(Canvas canvas, double cx, double cy) {
    // 2D cartoon wooden/green cutting board with handle + checkmark
    final boardRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy + 2), width: 64, height: 38),
      const Radius.circular(9),
    );
    canvas.drawRRect(
      boardRect.shift(const Offset(0, 2)),
      Paint()..color = Colors.black.withValues(alpha: 0.14),
    );
    canvas.drawRRect(boardRect, Paint()..color = const Color(0xFFE0F2F1));
    canvas.drawRRect(
      boardRect,
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    // Board handle hole on top
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy - 13), width: 16, height: 4),
        const Radius.circular(2),
      ),
      Paint()..color = accentColor.withValues(alpha: 0.65),
    );
    // Check badge
    canvas.drawCircle(Offset(cx, cy + 4), 11, Paint()..color = accentColor);
    final checkPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(cx - 4.5, cy + 4)
      ..lineTo(cx - 1, cy + 7.5)
      ..lineTo(cx + 5, cy + 0.5);
    canvas.drawPath(path, checkPaint);
  }

  void _drawSafeSupplyTrayIcon(Canvas canvas, double cx, double cy) {
    // 2D cartoon serving/supply tray with side handles + green safety shield checkmark
    final trayOuter = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy + 3), width: 78, height: 42),
      const Radius.circular(13),
    );
    canvas.drawRRect(
      trayOuter.shift(const Offset(0, 3)),
      Paint()..color = Colors.black.withValues(alpha: 0.16),
    );
    canvas.drawRRect(trayOuter, Paint()..color = const Color(0xFFD7CCC8));
    canvas.drawRRect(
      trayOuter,
      Paint()
        ..color = GameColors.woodBrown
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    // Side tray handles
    final handlePaint = Paint()..color = GameColors.woodWarm;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx - 41, cy + 3), width: 8, height: 18),
        const Radius.circular(4),
      ),
      handlePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx + 41, cy + 3), width: 8, height: 18),
        const Radius.circular(4),
      ),
      handlePaint,
    );

    // Inner clean mint supply mat
    final trayInner = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy + 3), width: 64, height: 30),
      const Radius.circular(9),
    );
    canvas.drawRRect(trayInner, Paint()..color = const Color(0xFFE8F5E9));

    // Specular edge highlight
    canvas.drawLine(
      Offset(cx - 24, cy - 9),
      Offset(cx + 22, cy - 9),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.72)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    // Green safe check badge
    canvas.drawCircle(Offset(cx, cy + 3), 12, Paint()..color = accentColor);
    final checkPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(cx - 4.8, cy + 3)
      ..lineTo(cx - 1.0, cy + 6.8)
      ..lineTo(cx + 5.2, cy - 0.5);
    canvas.drawPath(path, checkPaint);
  }

  void _drawWasteBinIcon(Canvas canvas, double cx, double cy) {
    // 2D cartoon red sorting bin with lid (tilted slightly open when hovered)
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy + 7), width: 42, height: 32),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      bodyRect.shift(const Offset(0, 2)),
      Paint()..color = Colors.black.withValues(alpha: 0.14),
    );
    canvas.drawRRect(bodyRect, Paint()..color = const Color(0xFFFFEBEE));
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    // Lid
    canvas.save();
    canvas.translate(cx - 22, cy - 10);
    if (isHighlighted) {
      canvas.rotate(-0.28);
    }
    final lidRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-2, -4, 48, 8),
      const Radius.circular(4),
    );
    canvas.drawRRect(lidRect, Paint()..color = accentColor);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(16, -8, 12, 4),
        const Radius.circular(2),
      ),
      Paint()..color = accentColor,
    );
    canvas.restore();

    // Red X symbol on bin front
    final xPaint = Paint()
      ..color = GameColors.dangerRed
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx - 5, cy + 2), Offset(cx + 5, cy + 12), xPaint);
    canvas.drawLine(Offset(cx + 5, cy + 2), Offset(cx - 5, cy + 12), xPaint);
  }
}
