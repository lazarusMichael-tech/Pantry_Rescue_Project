import '../models/ingredient.dart';

/// Maps visual keys and spoilage states to bundled transparent food/container PNGs,
/// supporting both Flutter's `Image.asset` and Flame's `Images` cache.
class FoodAssetCatalog {
  FoodAssetCatalog._();

  static const String mainMenuBackdropPath =
      'assets/images/ui/main_menu_kitchen_bg.png';

  static const Map<String, String> _baseAssets = {
    'banana': 'assets/images/foods/banana.png',
    'banana_ripe': 'assets/images/foods/banana_ripe.png',
    'mango': 'assets/images/foods/mango.png',
    'mango_ripe': 'assets/images/foods/mango_ripe.png',
    'fish': 'assets/images/foods/fish.png',
    'chili': 'assets/images/foods/chili.png',
    'cucumber': 'assets/images/foods/cucumber.png',
    'leafy_green': 'assets/images/foods/leafy_green.png',
    'ginger': 'assets/images/foods/ginger.png',
    'spider_flower': 'assets/images/foods/spider_flower.png',
    'cabbage': 'assets/images/foods/cabbage.png',
    'soybean': 'assets/images/foods/soybean.png',
    'tomato': 'assets/images/foods/tomato.png',
    'milk': 'assets/images/foods/milk.png',
    'can_good': 'assets/images/foods/can_good.png',
    'can_bulging': 'assets/images/foods/can_bulging.png',
    'pouch_good': 'assets/images/foods/vacuum_pouch.png',
    'vacuum_pouch': 'assets/images/foods/vacuum_pouch.png',
    'sterile_jar': 'assets/images/foods/sterile_jar.png',
    'pickle_jar': 'assets/images/foods/sterile_jar.png',
    'open_basket': 'assets/images/foods/open_basket.png',
    'thin_paper': 'assets/images/foods/thin_paper.png',
    'loose_plastic': 'assets/images/foods/loose_plastic.png',
    'metal_tin': 'assets/images/foods/metal_tin.png',
    'open_bowl': 'assets/images/foods/open_bowl.png',
  };

  static const Map<String, String> _spoiledAssets = {
    'banana': 'assets/images/foods/banana_spoiled.png',
    'fish': 'assets/images/foods/fish_spoiled.png',
    'tomato': 'assets/images/foods/tomato_spoiled.png',
    'can_good': 'assets/images/foods/can_bulging.png',
    'can_bulging': 'assets/images/foods/can_bulging.png',
  };

  /// All 26 distinct transparent food/container PNG asset paths bundled in pubspec.yaml.
  static const List<String> allFoodAssetPaths = [
    'assets/images/foods/banana.png',
    'assets/images/foods/banana_ripe.png',
    'assets/images/foods/banana_spoiled.png',
    'assets/images/foods/mango.png',
    'assets/images/foods/mango_ripe.png',
    'assets/images/foods/fish.png',
    'assets/images/foods/fish_spoiled.png',
    'assets/images/foods/chili.png',
    'assets/images/foods/cucumber.png',
    'assets/images/foods/leafy_green.png',
    'assets/images/foods/ginger.png',
    'assets/images/foods/spider_flower.png',
    'assets/images/foods/cabbage.png',
    'assets/images/foods/soybean.png',
    'assets/images/foods/tomato.png',
    'assets/images/foods/tomato_spoiled.png',
    'assets/images/foods/milk.png',
    'assets/images/foods/can_good.png',
    'assets/images/foods/can_bulging.png',
    'assets/images/foods/vacuum_pouch.png',
    'assets/images/foods/sterile_jar.png',
    'assets/images/foods/open_basket.png',
    'assets/images/foods/thin_paper.png',
    'assets/images/foods/loose_plastic.png',
    'assets/images/foods/metal_tin.png',
    'assets/images/foods/open_bowl.png',
  ];

  /// Resolves the Flutter asset path for [visualKey] and [spoilageSign].
  static String? assetPathFor(
    String visualKey, {
    SpoilageSign spoilageSign = SpoilageSign.none,
  }) {
    if (spoilageSign != SpoilageSign.none &&
        _spoiledAssets.containsKey(visualKey)) {
      return _spoiledAssets[visualKey];
    }
    return _baseAssets[visualKey];
  }

  /// Resolves the relative key expected by `Flame.images` (without `assets/images/`).
  static String? flameImageKeyFor(
    String visualKey, {
    SpoilageSign spoilageSign = SpoilageSign.none,
  }) {
    final full = assetPathFor(visualKey, spoilageSign: spoilageSign);
    if (full == null) return null;
    const prefix = 'assets/images/';
    return full.startsWith(prefix) ? full.substring(prefix.length) : full;
  }

  /// All Flame `Images` relative keys for preloading.
  static List<String> get allFlameImageKeys => allFoodAssetPaths
      .map(
        (path) => path.startsWith('assets/images/')
            ? path.substring('assets/images/'.length)
            : path,
      )
      .toList(growable: false);

  /// True when an extra runtime spoilage overlay (mold, stink wisps, bulging arc)
  /// should be painted on top of the PNG sprite because no dedicated spoiled art exists.
  static bool needsSpoilageOverlay(
    String visualKey,
    SpoilageSign spoilageSign,
  ) {
    if (spoilageSign == SpoilageSign.none) return false;
    return !_spoiledAssets.containsKey(visualKey);
  }
}
