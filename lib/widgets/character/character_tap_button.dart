import 'package:material_ui/material_ui.dart';

import '../../game/components/character/character_expression.dart';
import '../../utils/game_constants.dart';
import 'character_portrait.dart';

/// Compact recall/toggle button allowing the player to summon or hide MINT's
/// guidance panel from the HUD without cluttering the gameplay canvas.
class CharacterTapButton extends StatelessWidget {
  const CharacterTapButton({
    super.key,
    required this.expression,
    required this.isExpanded,
    required this.onPressed,
    this.hasUnreadTip = false,
  });

  final CharacterExpression expression;
  final bool isExpanded;
  final VoidCallback onPressed;
  final bool hasUnreadTip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: isExpanded ? 'ย่อคำแนะนำจากมิ้น' : 'เรียกคำแนะนำจากมิ้น (MINT)',
      child: Material(
        color: isExpanded ? GameColors.cleanTeal : GameColors.creamCard,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onPressed,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: hasUnreadTip
                    ? GameColors.orangePrimary
                    : GameColors.cleanTeal,
                width: 1.6,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                MintPortrait(
                  expression: expression,
                  size: 24,
                  showFrame: false,
                ),
                const SizedBox(width: 4),
                Text(
                  'มิ้น',
                  style: TextStyle(
                    color: isExpanded ? Colors.white : GameColors.textDark,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (hasUnreadTip && !isExpanded) ...[
                  const SizedBox(width: 3),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: GameColors.orangePrimary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
