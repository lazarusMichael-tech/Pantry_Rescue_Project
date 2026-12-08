import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/ending.dart';
import '../utils/game_constants.dart';

/// Atmospheric 16:9 backdrop renderer for Fallout 2-inspired Game Over slides
/// and Star-Based Multiple Endings.
///
/// Automatically loads [assetPath] if bundled in assets, and renders a rich,
/// multi-layer painted [CustomPainter] scene with sepia/film-grain vignette or
/// golden-hour light motes as first-class artwork.
class EndingSceneBackdrop extends StatefulWidget {
  const EndingSceneBackdrop({
    super.key,
    required this.sceneKey,
    required this.assetPath,
    required this.isGameOver,
    this.endingTier,
  });

  final String sceneKey;
  final String assetPath;
  final bool isGameOver;
  final EndingTier? endingTier;

  @override
  State<EndingSceneBackdrop> createState() => _EndingSceneBackdropState();
}

class _EndingSceneBackdropState extends State<EndingSceneBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    // Bounded finite entrance glow (never loops infinitely so battery & tests stay clean)
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant EndingSceneBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sceneKey != widget.sceneKey) {
      _glowController
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget scene = Image.asset(
      widget.assetPath,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => CustomPaint(
        painter: _EndingIllustrationPainter(
          sceneKey: widget.sceneKey,
          isGameOver: widget.isGameOver,
          endingTier: widget.endingTier,
        ),
        child: const SizedBox.expand(),
      ),
    );

    if (widget.isGameOver) {
      // Gritty Fallout 2 sepia & desaturated color grading
      scene = ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          0.393, 0.769, 0.189, 0, -18,
          0.349, 0.686, 0.168, 0, -22,
          0.272, 0.534, 0.131, 0, -26,
          0, 0, 0, 1, 0,
        ]),
        child: scene,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        scene,
        // Subtle film grain + scanline texture for Game Over slides
        if (widget.isGameOver)
          IgnorePointer(
            child: CustomPaint(
              painter: _FilmGrainVignettePainter(),
            ),
          ),
        // Atmospheric vignette & golden motes
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _glowController,
            builder: (context, _) {
              return CustomPaint(
                painter: _AtmosphereOverlayPainter(
                  isGameOver: widget.isGameOver,
                  endingTier: widget.endingTier,
                  revealT: Curves.easeOut.transform(_glowController.value),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _EndingIllustrationPainter extends CustomPainter {
  const _EndingIllustrationPainter({
    required this.sceneKey,
    required this.isGameOver,
    this.endingTier,
  });

  final String sceneKey;
  final bool isGameOver;
  final EndingTier? endingTier;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;

    switch (sceneKey) {
      case 'gameover_quality':
        _paintClosedKitchen(canvas, w, h);
        break;
      case 'gameover_preservation':
        _paintSpoiledWarehouse(canvas, w, h);
        break;
      case 'gameover_storage':
        _paintDesertedDistribution(canvas, w, h);
        break;
      case 'ending_normal':
        _paintNormalSunsetShelter(canvas, w, h);
        break;
      case 'ending_good':
        _paintGoodMorningKitchen(canvas, w, h);
        break;
      case 'ending_golden':
      default:
        _paintGoldenFoodSecurityCenter(canvas, w, h);
        break;
    }
  }

  void _paintClosedKitchen(Canvas canvas, double w, double h) {
    // Somber dusty room backdrop
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4B3D2C), Color(0xFF2B2118)],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // High slatted window casting diagonal dust beam
    final beam = Path()
      ..moveTo(w * 0.15, h * 0.08)
      ..lineTo(w * 0.34, h * 0.08)
      ..lineTo(w * 0.56, h * 0.88)
      ..lineTo(w * 0.24, h * 0.88)
      ..close();
    canvas.drawPath(
      beam,
      Paint()..color = const Color(0xFFD9C39A).withValues(alpha: 0.16),
    );

    // Closed wooden door on left with closure plaque
    final doorRect = Rect.fromLTWH(w * 0.12, h * 0.18, w * 0.22, h * 0.62);
    canvas.drawRect(doorRect, Paint()..color = const Color(0xFF5A4430));
    canvas.drawRect(
      doorRect,
      Paint()
        ..color = const Color(0xFF231910)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    // Closure notice paper pinned on door
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(w * 0.23, h * 0.38),
        width: w * 0.09,
        height: h * 0.14,
      ),
      Paint()..color = const Color(0xFFDCD0B8),
    );

    // Abandoned counter on right with spoiled jars
    canvas.drawRect(
      Rect.fromLTWH(w * 0.38, h * 0.62, w * 0.54, h * 0.28),
      Paint()..color = const Color(0xFF463626),
    );
    for (int i = 0; i < 4; i++) {
      final jx = w * (0.46 + i * 0.10);
      final jy = h * 0.55;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(jx, jy), width: 28, height: 38),
          const Radius.circular(6),
        ),
        Paint()..color = const Color(0xFF8C826E),
      );
      // Dark mold blotch inside jar
      canvas.drawCircle(
        Offset(jx - 3, jy + 2),
        6,
        Paint()..color = const Color(0xFF2C261D),
      );
    }

    // Quarantine hazard tape crisscrossing across scene
    final tapePaint = Paint()
      ..color = const Color(0xFFD4A024)
      ..strokeWidth = 14;
    canvas.drawLine(
      Offset(0, h * 0.44),
      Offset(w, h * 0.52),
      tapePaint,
    );
    canvas.drawLine(
      Offset(0, h * 0.68),
      Offset(w, h * 0.58),
      tapePaint,
    );
    final stripePaint = Paint()
      ..color = const Color(0xFF1F1914)
      ..strokeWidth = 5;
    for (double x = 20; x < w; x += 38) {
      canvas.drawLine(Offset(x, h * 0.42), Offset(x + 10, h * 0.50), stripePaint);
      canvas.drawLine(Offset(x, h * 0.64), Offset(x + 10, h * 0.60), stripePaint);
    }
  }

  void _paintSpoiledWarehouse(Canvas canvas, double w, double h) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3A2E22), Color(0xFF1D1712)],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // Tall mostly bare wooden storage racks
    final rackPaint = Paint()..color = const Color(0xFF53402E);
    for (int col = 0; col < 2; col++) {
      final rx = w * (0.14 + col * 0.52);
      canvas.drawRect(Rect.fromLTWH(rx, h * 0.14, 10, h * 0.66), rackPaint);
      canvas.drawRect(Rect.fromLTWH(rx + w * 0.22, h * 0.14, 10, h * 0.66), rackPaint);
      for (int shelf = 0; shelf < 3; shelf++) {
        canvas.drawRect(
          Rect.fromLTWH(rx, h * (0.26 + shelf * 0.20), w * 0.23, 8),
          rackPaint,
        );
      }
    }

    // Overturned spoiled crates in middle floor
    canvas.save();
    canvas.translate(w * 0.48, h * 0.72);
    canvas.rotate(-0.22);
    canvas.drawRect(
      const Rect.fromLTWH(-46, -26, 92, 52),
      Paint()..color = const Color(0xFF6B533B),
    );
    canvas.restore();

    canvas.drawRect(
      Rect.fromLTWH(w * 0.56, h * 0.68, 76, 48),
      Paint()..color = const Color(0xFF5A4531),
    );
    // Spoiled produce scattered
    for (int i = 0; i < 6; i++) {
      canvas.drawCircle(
        Offset(w * (0.38 + i * 0.05), h * (0.78 + (i % 2) * 0.04)),
        9,
        Paint()..color = const Color(0xFF463B2C),
      );
    }
  }

  void _paintDesertedDistribution(Canvas canvas, double w, double h) {
    // Hazy twilight desert sky & dry earth
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * 0.58),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF6E6251), Color(0xFF9E8D74)],
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.58)),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.58, w, h * 0.42),
      Paint()..color = const Color(0xFF5B4D3C),
    );

    // Pale dimmed sun on horizon
    canvas.drawCircle(
      Offset(w * 0.74, h * 0.42),
      w * 0.09,
      Paint()..color = const Color(0xFFEDE2C8).withValues(alpha: 0.75),
    );

    // Deserted relief tent silhouette
    final tent = Path()
      ..moveTo(w * 0.16, h * 0.62)
      ..lineTo(w * 0.34, h * 0.28)
      ..lineTo(w * 0.56, h * 0.28)
      ..lineTo(w * 0.64, h * 0.62)
      ..close();
    canvas.drawPath(tent, Paint()..color = const Color(0xFF473C30));

    // Empty folding table & tipped box
    canvas.drawRect(
      Rect.fromLTWH(w * 0.24, h * 0.64, w * 0.28, 10),
      Paint()..color = const Color(0xFF7D6B55),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.27, h * 0.67, 8, 36),
      Paint()..color = const Color(0xFF4A3D2F),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.46, h * 0.67, 8, 36),
      Paint()..color = const Color(0xFF4A3D2F),
    );
    canvas.save();
    canvas.translate(w * 0.66, h * 0.75);
    canvas.rotate(0.32);
    canvas.drawRect(
      const Rect.fromLTWH(-24, -18, 48, 36),
      Paint()..color = const Color(0xFF7A664E),
    );
    canvas.restore();
  }

  void _paintNormalSunsetShelter(Canvas canvas, double w, double h) {
    // Muted sunset-orange dusk sky
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * 0.64),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF5D4B63), Color(0xFFD97B43), Color(0xFFF2B263)],
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.64)),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.64, w, h * 0.36),
      Paint()..color = const Color(0xFF5D4634),
    );

    // Setting sun
    canvas.drawCircle(
      Offset(w * 0.78, h * 0.54),
      w * 0.08,
      Paint()..color = const Color(0xFFFFD180).withValues(alpha: 0.85),
    );

    // Community kitchen shelter with warm glowing lanterns
    final roof = Path()
      ..moveTo(w * 0.14, h * 0.44)
      ..lineTo(w * 0.42, h * 0.28)
      ..lineTo(w * 0.70, h * 0.44)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFF4E342E));
    canvas.drawRect(
      Rect.fromLTWH(w * 0.20, h * 0.44, w * 0.44, h * 0.26),
      Paint()..color = const Color(0xFFD7CCC8),
    );
    // Warm lit kitchen window
    canvas.drawRect(
      Rect.fromLTWH(w * 0.30, h * 0.50, w * 0.18, h * 0.12),
      Paint()..color = const Color(0xFFFFCA28),
    );
    // Hanging twilight lanterns
    for (final lx in [w * 0.24, w * 0.58]) {
      canvas.drawCircle(
        Offset(lx, h * 0.48),
        14,
        Paint()..color = const Color(0xFFFFB74D).withValues(alpha: 0.38),
      );
      canvas.drawCircle(
        Offset(lx, h * 0.48),
        6,
        Paint()..color = const Color(0xFFFFE082),
      );
    }
  }

  void _paintGoodMorningKitchen(Canvas canvas, double w, double h) {
    // Cheerful bright morning sky & green hills
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * 0.62),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF81D4FA), Color(0xFFFFF8E7)],
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.62)),
    );
    canvas.drawCircle(
      Offset(w * 0.80, h * 0.22),
      38,
      Paint()..color = GameColors.yellowLight,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.62, w, h * 0.38),
      Paint()..color = const Color(0xFF81C784),
    );

    // Clean bright rescue kitchen pavilion
    final roof = Path()
      ..moveTo(w * 0.14, h * 0.42)
      ..lineTo(w * 0.48, h * 0.24)
      ..lineTo(w * 0.82, h * 0.42)
      ..close();
    canvas.drawPath(roof, Paint()..color = GameColors.orangePrimary);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.20, h * 0.42, w * 0.56, h * 0.28),
      Paint()..color = GameColors.creamCard,
    );
    // Clean wooden service counter & colorful preserved jars
    canvas.drawRect(
      Rect.fromLTWH(w * 0.24, h * 0.58, w * 0.48, 18),
      Paint()..color = GameColors.woodLight,
    );
    final jarColors = [
      GameColors.greenLight,
      GameColors.orangeLight,
      GameColors.yellowPrimary,
      GameColors.cleanTeal,
    ];
    for (int i = 0; i < 4; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(w * (0.31 + i * 0.11), h * 0.53),
            width: 24,
            height: 28,
          ),
          const Radius.circular(6),
        ),
        Paint()..color = jarColors[i],
      );
    }
  }

  void _paintGoldenFoodSecurityCenter(Canvas canvas, double w, double h) {
    // Radiant golden-hour sky
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * 0.62),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFE082),
            Color(0xFFFFF8E1),
            Color(0xFFC8E6C9),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.62)),
    );
    // Golden sun + rays
    final sunCenter = Offset(w * 0.50, h * 0.24);
    canvas.drawCircle(
      sunCenter,
      68,
      Paint()..color = const Color(0xFFFFD54F).withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      sunCenter,
      36,
      Paint()..color = const Color(0xFFFFCA28),
    );

    // Lush sustainable community greenery
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.60, w, h * 0.40),
      Paint()..color = const Color(0xFF66BB6A),
    );
    for (final tx in [w * 0.12, w * 0.88]) {
      canvas.drawRect(
        Rect.fromLTWH(tx - 8, h * 0.44, 16, h * 0.22),
        Paint()..color = GameColors.woodBrown,
      );
      canvas.drawCircle(
        Offset(tx, h * 0.38),
        38,
        Paint()..color = GameColors.greenPrimary,
      );
    }

    // Flourishing model Food Security pantry building
    final roof = Path()
      ..moveTo(w * 0.22, h * 0.44)
      ..lineTo(w * 0.50, h * 0.26)
      ..lineTo(w * 0.78, h * 0.44)
      ..close();
    canvas.drawPath(roof, Paint()..color = GameColors.greenPrimary);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.26, h * 0.44, w * 0.48, h * 0.26),
      Paint()..color = GameColors.creamCard,
    );
    // Well-stocked FIFO display shelves
    for (int row = 0; row < 2; row++) {
      final sy = h * (0.50 + row * 0.09);
      canvas.drawRect(
        Rect.fromLTWH(w * 0.31, sy, w * 0.38, 6),
        Paint()..color = GameColors.woodBrown,
      );
      for (int i = 0; i < 6; i++) {
        canvas.drawCircle(
          Offset(w * (0.34 + i * 0.064), sy - 8),
          7,
          Paint()
            ..color = i.isEven
                ? GameColors.orangeLight
                : GameColors.yellowPrimary,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EndingIllustrationPainter oldDelegate) {
    return oldDelegate.sceneKey != sceneKey ||
        oldDelegate.isGameOver != isGameOver ||
        oldDelegate.endingTier != endingTier;
  }
}

class _FilmGrainVignettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 5) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
    final speckPaint = Paint()..color = Colors.white.withValues(alpha: 0.06);
    for (int i = 0; i < 40; i++) {
      final x = ((i * 97) % 100) / 100.0 * size.width;
      final y = ((i * 53) % 100) / 100.0 * size.height;
      canvas.drawCircle(Offset(x, y), 1.3, speckPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AtmosphereOverlayPainter extends CustomPainter {
  const _AtmosphereOverlayPainter({
    required this.isGameOver,
    required this.endingTier,
    required this.revealT,
  });

  final bool isGameOver;
  final EndingTier? endingTier;
  final double revealT;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Dramatic vignette border
    final vignetteColor = isGameOver
        ? Colors.black.withValues(alpha: 0.78)
        : (endingTier == EndingTier.normal
            ? const Color(0xFF2D1B12).withValues(alpha: 0.45)
            : Colors.black.withValues(alpha: 0.25));

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 0.95,
          colors: [Colors.transparent, vignetteColor],
          stops: const [0.38, 1.0],
        ).createShader(rect),
    );

    // Golden floating light motes for True / Golden Food Security Ending
    if (!isGameOver && endingTier == EndingTier.trueGolden) {
      final motePaint = Paint()
        ..color =
            const Color(0xFFFFE082).withValues(alpha: 0.55 * revealT);
      for (int i = 0; i < 14; i++) {
        final angle = i * 1.1;
        final x = ((i * 73 + 29) % 96 + 2) / 100.0 * size.width;
        final y = ((i * 41 + 17) % 75 + 5) / 100.0 * size.height -
            math.sin(angle) * 8 * revealT;
        canvas.drawCircle(Offset(x, y), (i % 3 + 2.5), motePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AtmosphereOverlayPainter oldDelegate) {
    return oldDelegate.revealT != revealT ||
        oldDelegate.isGameOver != isGameOver ||
        oldDelegate.endingTier != endingTier;
  }
}
