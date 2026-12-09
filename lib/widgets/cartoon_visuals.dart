import 'package:material_ui/material_ui.dart';

import '../data/food_asset_catalog.dart';
import '../game/components/ingredient_token_component.dart';
import '../models/ingredient.dart';
import '../utils/game_constants.dart';

/// Clean 2D food & container icon widget that renders appetizing transparent PNG
/// artwork from `assets/images/foods/` when available, with layered spoilage
/// cues when needed and upgraded multi-layer CustomPainter fallback for tests.
class CartoonFoodIcon extends StatelessWidget {
  const CartoonFoodIcon({
    super.key,
    required this.visualKey,
    this.assetPath,
    this.spoilageSign = SpoilageSign.none,
    this.size = 56,
  });

  final String visualKey;
  final String? assetPath;
  final SpoilageSign spoilageSign;
  final double size;

  @override
  Widget build(BuildContext context) {
    final resolvedPath = assetPath ??
        FoodAssetCatalog.assetPathFor(
          visualKey,
          spoilageSign: spoilageSign,
        );

    if (resolvedPath != null && resolvedPath.isNotEmpty) {
      final image = Image.asset(
        resolvedPath,
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) => _paintedIcon(),
      );

      if (FoodAssetCatalog.needsSpoilageOverlay(visualKey, spoilageSign)) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              image,
              IgnorePointer(
                child: CustomPaint(
                  size: Size.square(size),
                  painter: _SpoilageOverlayPainter(spoilageSign: spoilageSign),
                ),
              ),
            ],
          ),
        );
      }
      return image;
    }

    return _paintedIcon();
  }

  Widget _paintedIcon() {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CartoonFoodPainter(
          visualKey: visualKey,
          spoilageSign: spoilageSign,
        ),
      ),
    );
  }
}

class _SpoilageOverlayPainter extends CustomPainter {
  const _SpoilageOverlayPainter({required this.spoilageSign});

  final SpoilageSign spoilageSign;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.42;
    drawSpoilageEffectOverlay(
      canvas: canvas,
      center: center,
      radius: radius,
      spoilageSign: spoilageSign,
    );
  }

  @override
  bool shouldRepaint(covariant _SpoilageOverlayPainter oldDelegate) =>
      oldDelegate.spoilageSign != spoilageSign;
}

class _CartoonFoodPainter extends CustomPainter {
  const _CartoonFoodPainter({
    required this.visualKey,
    required this.spoilageSign,
  });

  final String visualKey;
  final SpoilageSign spoilageSign;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.42;

    if (_isEquipmentKey(visualKey)) {
      _drawEquipment(canvas, center, radius);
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

  bool _isEquipmentKey(String key) {
    return key == 'dehydrator' ||
        key == 'sun_rack' ||
        key == 'pickle_jar' ||
        key == 'ferment_crock' ||
        key == 'cooking_pot' ||
        key == 'pantry_shelf' ||
        key == 'emblem';
  }

  void _drawEquipment(Canvas canvas, Offset center, double r) {
    final outline = Paint()
      ..color = GameColors.woodBrown
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    switch (visualKey) {
      case 'dehydrator':
        final box = RRect.fromRectAndRadius(
          Rect.fromCenter(center: center, width: r * 1.8, height: r * 1.5),
          const Radius.circular(8),
        );
        canvas.drawRRect(box, Paint()..color = GameColors.orangeLight);
        canvas.drawRRect(box, outline);
        canvas.drawRect(
          Rect.fromCenter(
            center: center + Offset(0, r * 0.1),
            width: r * 1.25,
            height: r * 0.85,
          ),
          Paint()..color = const Color(0xFFFFE0B2),
        );
        break;
      case 'sun_rack':
        canvas.drawCircle(
          center + Offset(r * 0.45, -r * 0.45),
          r * 0.42,
          Paint()..color = GameColors.yellowLight,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: center + Offset(0, r * 0.25),
              width: r * 1.8,
              height: r * 0.55,
            ),
            const Radius.circular(6),
          ),
          Paint()..color = const Color(0xFFBCAAA4),
        );
        break;
      case 'pickle_jar':
      case 'ferment_crock':
        final color = visualKey == 'pickle_jar'
            ? const Color(0xFFB2DFDB)
            : const Color(0xFFD7CCC8);
        final jar = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: center + Offset(0, r * 0.12),
            width: r * 1.3,
            height: r * 1.5,
          ),
          const Radius.circular(10),
        );
        canvas.drawRRect(jar, Paint()..color = color);
        canvas.drawRRect(jar, outline);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: center - Offset(0, r * 0.68),
              width: r * 1.0,
              height: r * 0.34,
            ),
            const Radius.circular(4),
          ),
          Paint()..color = GameColors.orangePrimary,
        );
        break;
      case 'cooking_pot':
        final pot = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: center + Offset(0, r * 0.12),
            width: r * 1.65,
            height: r * 1.05,
          ),
          const Radius.circular(10),
        );
        canvas.drawRRect(pot, Paint()..color = const Color(0xFF90A4AE));
        canvas.drawRRect(pot, outline);
        canvas.drawOval(
          Rect.fromCenter(
            center: center - Offset(0, r * 0.32),
            width: r * 1.45,
            height: r * 0.42,
          ),
          Paint()..color = GameColors.yellowLight,
        );
        break;
      case 'pantry_shelf':
        for (int row = -1; row <= 1; row += 2) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: center + Offset(0, row * r * 0.4),
                width: r * 1.85,
                height: r * 0.25,
              ),
              const Radius.circular(3),
            ),
            Paint()..color = GameColors.woodLight,
          );
        }
        canvas.drawCircle(
          center + Offset(-r * 0.45, -r * 0.65),
          r * 0.22,
          Paint()..color = GameColors.greenLight,
        );
        canvas.drawCircle(
          center + Offset(r * 0.35, r * 0.15),
          r * 0.22,
          Paint()..color = GameColors.orangeLight,
        );
        break;
      case 'emblem':
        canvas.drawCircle(center, r * 0.95, Paint()..color = GameColors.greenSoft);
        canvas.drawCircle(center, r * 0.95, outline);
        canvas.drawCircle(
          center,
          r * 0.62,
          Paint()..color = GameColors.orangeLight,
        );
        canvas.drawCircle(
          center,
          r * 0.34,
          Paint()..color = GameColors.yellowLight,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _CartoonFoodPainter oldDelegate) {
    return oldDelegate.visualKey != visualKey ||
        oldDelegate.spoilageSign != spoilageSign;
  }
}
