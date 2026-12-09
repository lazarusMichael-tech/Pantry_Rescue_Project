import 'package:material_ui/material_ui.dart';

import '../../game/components/character/character_expression.dart';
import '../../utils/game_constants.dart';

/// Displays MINT's original 330x330 RGBA character artwork on a warm high-contrast
/// backdrop, seamlessly clipping away the top-left artist watermark corner while
/// keeping her beret, face, and expression crisp.
class MintPortrait extends StatelessWidget {
  const MintPortrait({
    super.key,
    required this.expression,
    this.size = 104,
    this.showFrame = true,
    this.isDangerTint = false,
    this.showDarkBackdrop = true,
    this.goldenGlow = false,
  });

  final CharacterExpression expression;
  final double size;
  final bool showFrame;
  final bool isDangerTint;
  final bool showDarkBackdrop;
  final bool goldenGlow;

  @override
  Widget build(BuildContext context) {
    final borderColor = goldenGlow
        ? GameColors.yellowPrimary
        : (isDangerTint
            ? GameColors.dangerRed
            : (expression == CharacterExpression.pout
                ? GameColors.orangePrimary
                : GameColors.cleanTeal));

    final clippedImage = ClipPath(
      clipper: const _MintWatermarkClipper(),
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
            color: const Color(0xFF3E2723),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Text(
            'MINT',
            style: TextStyle(
              color: Color(0xFFFFD54F),
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );

    final animated = AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOutBack,
      child: clippedImage,
    );

    if (!showFrame) {
      if (showDarkBackdrop) {
        return Container(
          width: size,
          height: size,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.1),
              radius: 0.9,
              colors: isDangerTint
                  ? const [Color(0xFF6B2A25), Color(0xFF331412)]
                  : const [Color(0xFF53392E), Color(0xFF2B1C16)],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor.withValues(alpha: 0.85),
              width: 1.5,
            ),
          ),
          child: animated,
        );
      }
      return SizedBox(width: size, height: size, child: animated);
    }

    return Container(
      width: size + 10,
      height: size + 10,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.15),
          radius: 0.92,
          colors: goldenGlow
              ? const [Color(0xFF705327), Color(0xFF352414)]
              : (isDangerTint
                  ? const [Color(0xFF662420), Color(0xFF2B110F)]
                  : const [Color(0xFF563B30), Color(0xFF261813)]),
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 2.4),
        boxShadow: [
          BoxShadow(
            color: (goldenGlow ? GameColors.yellowPrimary : borderColor)
                .withValues(alpha: 0.34),
            offset: const Offset(0, 3),
            blurRadius: goldenGlow ? 12 : 6,
          ),
        ],
      ),
      child: animated,
    );
  }
}

/// Clips away the small katakana watermark wedge in the top-left transparent margin
/// of the original 330x330 character sprites without touching MINT's beret contour.
class _MintWatermarkClipper extends CustomClipper<Path> {
  const _MintWatermarkClipper();

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(w * 0.285, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..lineTo(0, h * 0.112)
      ..lineTo(w * 0.185, h * 0.098)
      ..lineTo(w * 0.258, h * 0.052)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
