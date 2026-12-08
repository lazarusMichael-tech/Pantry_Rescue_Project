import 'package:flame/components.dart';

import 'character_expression.dart';

/// Flame [PositionComponent] hosting MINT's 4 original PNG sprites inside Flame
/// scenes when needed, safely caching loaded [Sprite]s per expression.
class MintCharacterComponent extends PositionComponent {
  MintCharacterComponent({
    CharacterExpression initialExpression = CharacterExpression.normal,
    super.position,
    super.size,
    super.anchor = Anchor.bottomRight,
    super.priority = 12,
  }) : _expression = initialExpression;

  CharacterExpression _expression;
  final Map<String, Sprite> _spriteCache = {};
  SpriteComponent? _spriteNode;

  CharacterExpression get expression => _expression;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _loadAndApply(_expression);
  }

  Future<void> setExpression(CharacterExpression next) async {
    _expression = next;
    await _loadAndApply(next);
  }

  Future<void> _loadAndApply(CharacterExpression expr) async {
    final path = expr.assetPath.replaceFirst('assets/images/', '');
    try {
      final sprite = _spriteCache[path] ?? await Sprite.load(path);
      _spriteCache[path] = sprite;
      if (_spriteNode == null) {
        _spriteNode = SpriteComponent(sprite: sprite, size: size);
        add(_spriteNode!);
      } else {
        _spriteNode!.sprite = sprite;
      }
    } catch (_) {
      // Safe no-op fallback if asset bundle isn't attached in pure unit tests.
    }
  }
}
