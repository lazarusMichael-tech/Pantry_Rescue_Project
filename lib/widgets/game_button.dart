import 'package:material_ui/material_ui.dart';

import '../services/audio_service.dart';
import '../utils/game_constants.dart';

/// Tactile 2D mobile game button with glossy upper bevel, subtle vertical depth
/// gradient, solid bottom 3D lip shadow, and scale-bounce press physics.
class GameButton extends StatefulWidget {
  const GameButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.backgroundColor = GameColors.greenPrimary,
    this.foregroundColor = Colors.white,
    this.compact = false,
    this.expand = false,
    this.isPrimaryHero = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool compact;
  final bool expand;
  final bool isPrimaryHero;

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null;
    final bg = isDisabled ? GameColors.lockGrey : widget.backgroundColor;
    final lighter = Color.lerp(bg, Colors.white, 0.16) ?? bg;
    final darker = Color.lerp(bg, Colors.black, 0.28) ?? bg;
    final border = widget.isPrimaryHero && !isDisabled
        ? (Color.lerp(GameColors.yellowLight, darker, 0.35) ?? darker)
        : darker;
    final radius = widget.compact ? 13.0 : (widget.isPrimaryHero ? 19.0 : 16.0);

    final buttonBody = AnimatedScale(
      scale: (_pressed && !isDisabled) ? 0.94 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        transform: Matrix4.translationValues(
          0,
          (_pressed && !isDisabled) ? 2.5 : 0.0,
          0,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDisabled ? [bg, bg] : [lighter, bg],
          ),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: border,
            width: widget.isPrimaryHero ? 2.6 : 2.2,
          ),
          boxShadow: isDisabled
              ? null
              : [
                  BoxShadow(
                    color: darker,
                    offset: Offset(
                      0,
                      _pressed ? 1 : (widget.isPrimaryHero ? 4.5 : 3.5),
                    ),
                    blurRadius: 0,
                  ),
                  if (widget.isPrimaryHero)
                    BoxShadow(
                      color: bg.withValues(alpha: 0.30),
                      offset: const Offset(0, 6),
                      blurRadius: 10,
                    ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTapDown: isDisabled ? null : (_) => _setPressed(true),
            onTapCancel: () => _setPressed(false),
            onTapUp: (_) => _setPressed(false),
            onTap: isDisabled
                ? null
                : () {
                    AudioService.instance.playButtonClick();
                    widget.onPressed?.call();
                  },
            borderRadius: BorderRadius.circular(radius),
            child: Stack(
              children: [
                if (!isDisabled)
                  Positioned(
                    top: 2,
                    left: 8,
                    right: 8,
                    height: widget.compact ? 5 : 7,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0.34),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.compact ? 12 : 16,
                    vertical: widget.compact
                        ? 8
                        : (widget.isPrimaryHero ? 13 : 11),
                  ),
                  child: Row(
                    mainAxisSize:
                        widget.expand ? MainAxisSize.max : MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(
                          widget.icon,
                          color: widget.foregroundColor,
                          size: widget.compact
                              ? 18
                              : (widget.isPrimaryHero ? 23 : 20),
                        ),
                        const SizedBox(width: 7),
                      ],
                      Flexible(
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: widget.foregroundColor,
                            fontSize: widget.compact
                                ? 13
                                : (widget.isPrimaryHero ? 16 : 15),
                            fontWeight: FontWeight.w900,
                            shadows: widget.foregroundColor == Colors.white
                                ? [
                                    Shadow(
                                      color: Colors.black.withValues(alpha: 0.3),
                                      offset: const Offset(0, 1),
                                      blurRadius: 1,
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (widget.expand) {
      return SizedBox(width: double.infinity, child: buttonBody);
    }
    return buttonBody;
  }
}
