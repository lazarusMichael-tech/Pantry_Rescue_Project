import 'package:material_ui/material_ui.dart';

import '../../models/level.dart';
import '../../utils/game_constants.dart';
import '../game_button.dart';

/// Responsive Pause modal overlay for [GameplayScreen].
class PauseOverlay extends StatelessWidget {
  const PauseOverlay({
    super.key,
    required this.level,
    required this.onResume,
    required this.onRestart,
    required this.onExit,
  });

  final LevelModel level;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.65),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 350, maxHeight: 330),
          child: Container(
            margin: const EdgeInsets.all(14),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: GameColors.creamCard,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: GameColors.woodBrown, width: 3),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'พักครัวชั่วคราว (Paused)',
                    style: TextStyle(
                      color: GameColors.textDark,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'ด่านที่ ${level.levelNumber}: ${level.titleTh}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: GameColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 14),
                  GameButton(
                    label: 'เล่นต่อ (Resume)',
                    icon: Icons.play_arrow_rounded,
                    backgroundColor: GameColors.greenPrimary,
                    expand: true,
                    onPressed: onResume,
                  ),
                  const SizedBox(height: 10),
                  GameButton(
                    label: 'เริ่มด่านใหม่ (Restart)',
                    icon: Icons.refresh_rounded,
                    backgroundColor: GameColors.orangePrimary,
                    expand: true,
                    onPressed: onRestart,
                  ),
                  const SizedBox(height: 10),
                  GameButton(
                    label: 'ออกจากด่าน',
                    icon: Icons.exit_to_app_rounded,
                    backgroundColor: GameColors.woodLight,
                    expand: true,
                    onPressed: onExit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
