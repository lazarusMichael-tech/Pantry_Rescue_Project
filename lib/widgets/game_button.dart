import 'package:material_ui/material_ui.dart';

import '../services/audio_service.dart';
import '../utils/game_constants.dart';

/// Tactile 2D cartoon button with bottom depth shadow, scale-bounce micro-animation
/// on press, rounded corners, and built-in click sound feedback.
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
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool compact;
  final bool expand;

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
    final darker = Color.lerp(bg, Colors.black, 0.24) ?? bg;
    final radius = widget.compact ? 12.0 : 16.0;

    final buttonBody = AnimatedScale(
      scale: (_pressed && !isDisabled) ? 0.95 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        transform: Matrix4.translationValues(
          0,
          (_pressed && !isDisabled) ? 2.0 : 0.0,
          0,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: darker, width: 2),
          boxShadow: isDisabled
              ? null
              : [
                  BoxShadow(
                    color: darker,
                    offset: Offset(0, _pressed ? 1 : 3),
                    blurRadius: 0,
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
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.compact ? 12 : 16,
                vertical: widget.compact ? 8 : 11,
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
                      size: widget.compact ? 18 : 20,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: widget.foregroundColor,
                        fontSize: widget.compact ? 13 : 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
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
