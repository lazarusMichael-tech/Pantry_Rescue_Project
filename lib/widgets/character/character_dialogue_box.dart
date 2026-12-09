import 'package:material_ui/material_ui.dart';

import '../../data/character_data.dart';
import '../../game/components/character/character_expression.dart';
import '../../utils/game_constants.dart';

/// Speech bubble displaying MINT's dialogue line with Tap-to-continue,
/// Skip, and Minimize controls without cluttering the screen.
class CharacterDialogueBox extends StatelessWidget {
  const CharacterDialogueBox({
    super.key,
    required this.line,
    required this.hasNextLine,
    this.onTapNext,
    this.onSkip,
    this.onMinimize,
    this.compact = false,
  });

  final CharacterDialogueLine line;
  final bool hasNextLine;
  final VoidCallback? onTapNext;
  final VoidCallback? onSkip;
  final VoidCallback? onMinimize;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final danger = line.isSafetyCritical ||
        line.expression == CharacterExpression.worried;
    final accent = danger ? GameColors.dangerRed : GameColors.cleanTeal;
    final bg = danger ? const Color(0xFFFFF5F5) : GameColors.creamCard;
    final isTap = line.mode == DialogueMode.tap;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: isTap ? onTapNext : null,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(compact ? 6 : 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent, width: 1.8),
          boxShadow: const [
            BoxShadow(color: Colors.black12, offset: Offset(0, 2), blurRadius: 4),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      danger
                          ? '${CharacterData.characterNameTh} • เตือนความปลอดภัย'
                          : CharacterData.characterNameTh,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                if (onMinimize != null) ...[
                  const SizedBox(width: 4),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: onMinimize,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      child: Text(
                        'ย่อ',
                        style: TextStyle(
                          color: GameColors.textMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: compact ? 2 : 5),
            Text(
              line.textTh,
              style: TextStyle(
                color: GameColors.textDark,
                fontSize: compact ? 10.5 : 12.0,
                fontWeight: FontWeight.w600,
                height: compact ? 1.24 : 1.35,
              ),
            ),
            if (isTap && (onTapNext != null || onSkip != null)) ...[
              SizedBox(height: compact ? 3 : 6),
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (onSkip != null)
                      Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: onSkip,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: compact ? 3 : 4,
                            ),
                            child: Text(
                              'ข้าม',
                              style: TextStyle(
                                color: GameColors.textMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (onTapNext != null)
                      Material(
                        color: accent,
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: onTapNext,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: compact ? 3 : 5,
                            ),
                            child: Text(
                              hasNextLine ? 'ถัดไป' : 'เข้าใจแล้ว',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
