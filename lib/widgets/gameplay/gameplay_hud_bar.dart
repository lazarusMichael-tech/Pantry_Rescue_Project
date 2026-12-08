import 'package:material_ui/material_ui.dart';

import '../../game/components/character/character_controller.dart';
import '../../game/systems/gameplay_controller.dart';
import '../../utils/game_constants.dart';
import '../character/character_tap_button.dart';
import '../progress_bar.dart';

/// Compact responsive top HUD bar for Landscape Gameplay.
/// Uses [FittedBox] on metrics so compact phones (568x320 / 640x360)
/// with active countdown timers never overflow horizontally.
class GameplayHudBar extends StatelessWidget {
  const GameplayHudBar({
    super.key,
    required this.controller,
    required this.onHelpPressed,
    required this.onPausePressed,
    this.characterController,
  });

  final GameplayController controller;
  final VoidCallback onHelpPressed;
  final VoidCallback onPausePressed;
  final CharacterController? characterController;

  @override
  Widget build(BuildContext context) {
    final level = controller.level;
    final seconds = controller.remainingSeconds;

    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: const BoxDecoration(
        color: GameColors.woodBrown,
        boxShadow: [
          BoxShadow(color: Colors.black26, offset: Offset(0, 2), blurRadius: 3),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: GameColors.orangePrimary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'ด่าน ${level.levelNumber}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: 3,
            child: Text(
              level.titleTh,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: GameProgressBar(
              value: controller.overallProgress,
              fillColor: GameColors.yellowLight,
              height: 11,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            flex: 4,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...List.generate(controller.maxHearts, (i) {
                    final alive = i < controller.hearts;
                    return Icon(
                      alive
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: alive ? const Color(0xFFFF5252) : Colors.white38,
                      size: 18,
                    );
                  }),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${controller.score} คะแนน',
                      style: const TextStyle(
                        color: GameColors.yellowLight,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (seconds != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: seconds <= 30
                            ? GameColors.dangerRed
                            : Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${seconds}s',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (characterController != null) ...[
            const SizedBox(width: 6),
            ListenableBuilder(
              listenable: characterController!,
              builder: (context, _) => CharacterTapButton(
                expression: characterController!.expression,
                isExpanded: characterController!.isPanelExpanded,
                hasUnreadTip: characterController!.hasActiveDialogue,
                onPressed: () => characterController!.togglePanel(
                  levelNumber: controller.level.levelNumber,
                  phase: controller.phase,
                ),
              ),
            ),
          ],
          IconButton(
            onPressed: onHelpPressed,
            icon: const Icon(Icons.help_outline_rounded, color: Colors.white),
            iconSize: 20,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            tooltip: 'วิธีเล่น',
          ),
          IconButton(
            onPressed: onPausePressed,
            icon: const Icon(
              Icons.pause_circle_filled_rounded,
              color: GameColors.yellowLight,
            ),
            iconSize: 24,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            tooltip: 'หยุดเกม',
          ),
        ],
      ),
    );
  }
}
