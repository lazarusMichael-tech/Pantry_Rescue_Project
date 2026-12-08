import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils/game_constants.dart';

/// Floating feedback badge that rises and fades out on the Flame canvas.
/// Caches its [TextPainter] during [onLoad] to avoid per-frame text layout.
class FeedbackEffectComponent extends PositionComponent {
  FeedbackEffectComponent({
    required this.text,
    required this.isPositive,
    required Vector2 startPosition,
    this.onFinished,
  }) : super(
          position: startPosition,
          anchor: Anchor.center,
          priority: 50,
        );

  final String text;
  final bool isPositive;
  final VoidCallback? onFinished;

  double _elapsed = 0;
  static const double _duration = 1.15;
  late final TextPainter _textPainter;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    position.y -= dt * 36;
    if (_elapsed >= _duration) {
      onFinished?.call();
      removeFromParent();
    }
  }

  @override
  void onRemove() {
    onFinished?.call();
    super.onRemove();
  }

  @override
  void render(Canvas canvas) {
    final alpha = (1.0 - (_elapsed / _duration)).clamp(0.0, 1.0);
    final bgColor = (isPositive ? GameColors.greenPrimary : GameColors.dangerRed)
        .withValues(alpha: alpha * 0.92);

    const padX = 12.0;
    const padY = 6.0;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset.zero,
        width: _textPainter.width + padX * 2,
        height: _textPainter.height + padY * 2,
      ),
      const Radius.circular(14),
    );
    canvas.drawRRect(rrect, Paint()..color = bgColor);
    if (alpha > 0.25) {
      _textPainter.paint(
        canvas,
        Offset(-_textPainter.width / 2, -_textPainter.height / 2),
      );
    }
  }
}
