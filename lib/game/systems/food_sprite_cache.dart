import 'package:flame/components.dart';
import 'package:flame/flame.dart';

import '../../data/food_asset_catalog.dart';
import '../../models/ingredient.dart';

/// Synchronous 60 FPS Sprite lookup cache backed by `Flame.images`.
/// Preloads all bundled food/container PNGs asynchronously without blocking
/// `FlameGame.onLoad()` or stalling `FakeAsync` widget tests.
class FoodSpriteCache {
  FoodSpriteCache._();

  static final FoodSpriteCache instance = FoodSpriteCache._();

  final Map<String, Sprite> _sprites = <String, Sprite>{};
  bool _warmedUp = false;
  Future<void>? _warmUpFuture;

  Sprite? getSprite(
    String visualKey, {
    SpoilageSign spoilageSign = SpoilageSign.none,
  }) {
    final key = FoodAssetCatalog.flameImageKeyFor(
      visualKey,
      spoilageSign: spoilageSign,
    );
    if (key == null) return null;
    return _sprites[key];
  }

  Future<void> warmUpAll() {
    if (_warmedUp) return Future<void>.value();
    return _warmUpFuture ??= _loadAllSafely();
  }

  Future<void> _loadAllSafely() async {
    for (final key in FoodAssetCatalog.allFlameImageKeys) {
      if (_sprites.containsKey(key)) continue;
      try {
        final image = await Flame.images.load(key);
        _sprites[key] = Sprite(image);
      } catch (_) {
        // Fallback to multi-layer CustomPainter glyph cleanly in tests or missing assets.
      }
    }
    _warmedUp = true;
  }

  void clearForTest() {
    _sprites.clear();
    _warmedUp = false;
    _warmUpFuture = null;
  }
}
