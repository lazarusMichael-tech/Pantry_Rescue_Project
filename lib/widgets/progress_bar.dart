import 'package:material_ui/material_ui.dart';

import '../utils/game_constants.dart';

/// Smooth cartoon progress bar used in the Gameplay HUD and minigame meters.
class GameProgressBar extends StatelessWidget {
  const GameProgressBar({
    super.key,
    required this.value,
    this.label,
    this.fillColor = GameColors.greenLight,
    this.height = 14,
  });

  final double value;
  final String? label;
  final Color fillColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: GameColors.textDark,
            ),
          ),
          const SizedBox(height: 3),
        ],
        Container(
          height: height,
          decoration: BoxDecoration(
            color: GameColors.woodWarm.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(height / 2),
            border: Border.all(color: GameColors.woodLight, width: 1.5),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(height / 2),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: clamped),
              duration: const Duration(milliseconds: 240),
              builder: (context, animatedValue, _) {
                return FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: animatedValue,
                  child: Container(
                    decoration: BoxDecoration(
                      color: fillColor,
                      borderRadius: BorderRadius.circular(height / 2),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
