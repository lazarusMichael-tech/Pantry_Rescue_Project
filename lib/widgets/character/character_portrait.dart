import 'package:material_ui/material_ui.dart';

import '../../game/components/character/character_expression.dart';
import '../../utils/game_constants.dart';

/// Displays MINT's original character artwork cleanly with smooth expression
/// switching and zero distortion or cropping.
class MintPortrait extends StatelessWidget {
  const MintPortrait({
    super.key,
    required this.expression,
    this.size = 104,
    this.showFrame = true,
    this.isDangerTint = false,
  });

  final CharacterExpression expression;
  final double size;
  final bool showFrame;
  final bool isDangerTint;

  @override
  Widget build(BuildContext context) {
    final borderColor = isDangerTint
        ? GameColors.dangerRed
        : (expression == CharacterExpression.pout
            ? GameColors.orangePrimary
            : GameColors.cleanTeal);

    final image = AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: Image.asset(
        expression.assetPath,
        key: ValueKey<String>(expression.assetPath),
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        semanticLabel: 'มิ้น (${expression.labelTh})',
        errorBuilder: (context, _, _) => Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: GameColors.tealSoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Text(
            'MINT',
            style: TextStyle(
              color: GameColors.cleanTeal,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );

    if (!showFrame) {
      return SizedBox(width: size, height: size, child: image);
    }

    return Container(
      width: size + 8,
      height: size + 8,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDangerTint ? GameColors.dangerSoft : const Color(0xFFEAF7F5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.16),
            offset: const Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: image,
    );
  }
}
