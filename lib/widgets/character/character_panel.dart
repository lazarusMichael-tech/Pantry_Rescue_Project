import 'package:material_ui/material_ui.dart';

import '../../data/character_data.dart';
import '../../game/components/character/character_controller.dart';
import '../../game/components/character/character_expression.dart';
import '../../utils/game_constants.dart';
import 'character_dialogue_box.dart';
import 'character_portrait.dart';

/// Full Side Character Panel (~27% width) showing MINT's clear expression
/// portrait on a high-contrast warm cocoa frame and dialogue box beneath.
class CharacterSidePanel extends StatelessWidget {
  const CharacterSidePanel({
    super.key,
    required this.controller,
    this.onCloseOrMinimize,
    this.compact = false,
  });

  final CharacterController controller;
  final VoidCallback? onCloseOrMinimize;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final line = controller.currentLine ??
        const CharacterDialogueLine(
          textTh:
              'มีอะไรให้ช่วยไหม? ถ้าสงสัยขั้นตอนไหนแตะดูคำแนะนำได้นะ... ไม่ได้ว่างมากหรอก แต่จะบอกให้ก็ได้!',
          expression: CharacterExpression.normal,
          mode: DialogueMode.auto,
        );

    return Container(
      margin: EdgeInsets.fromLTRB(4, compact ? 2 : 4, 6, compact ? 4 : 6),
      padding: EdgeInsets.all(compact ? 6 : 9),
      decoration: BoxDecoration(
        color: GameColors.creamCard.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: line.isSafetyCritical
              ? GameColors.dangerRed
              : GameColors.woodBrown,
          width: 2.2,
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black26, offset: Offset(0, 3), blurRadius: 6),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    CharacterData.characterRoleTh,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: GameColors.cleanTeal,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: onCloseOrMinimize ?? controller.collapsePanel,
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(
                      Icons.close_fullscreen_rounded,
                      size: 16,
                      color: GameColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            MintPortrait(
              expression: controller.expression,
              size: compact ? 58 : 94,
              isDangerTint: line.isSafetyCritical,
            ),
            const SizedBox(height: 3),
            CharacterDialogueBox(
              line: line,
              hasNextLine: controller.hasNextLine,
              compact: compact,
              onTapNext: controller.advanceDialogue,
              onSkip: controller.skipDialogue,
              onMinimize: onCloseOrMinimize ?? controller.collapsePanel,
            ),
          ],
        ),
      ),
    );
  }
}

/// Non-intrusive inline MINT companion strip shown in active Flame canvas phases
/// with a larger framed expression portrait so MINT reacts visibly without
/// obstructing drag zones.
class CharacterCompactBanner extends StatelessWidget {
  const CharacterCompactBanner({
    super.key,
    required this.line,
    required this.expression,
    this.onTapExpand,
  });

  final CharacterDialogueLine line;
  final CharacterExpression expression;
  final VoidCallback? onTapExpand;

  @override
  Widget build(BuildContext context) {
    final danger = line.isSafetyCritical ||
        expression == CharacterExpression.worried;
    final accent = danger
        ? GameColors.dangerRed
        : (expression == CharacterExpression.pout
            ? GameColors.orangePrimary
            : GameColors.cleanTeal);

    return Material(
      color: danger
          ? const Color(0xFFFFEBEE).withValues(alpha: 0.96)
          : GameColors.creamCard.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(14),
      elevation: 3,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTapExpand,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: accent, width: 1.8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              MintPortrait(
                expression: expression,
                size: 42,
                showFrame: false,
                isDangerTint: danger,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'มิ้น: ${line.textTh}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: danger ? GameColors.dangerRed : GameColors.textDark,
                    fontSize: 11.2,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
