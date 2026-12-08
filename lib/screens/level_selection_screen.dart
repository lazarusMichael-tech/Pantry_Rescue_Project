import 'package:material_ui/material_ui.dart';

import '../data/character_data.dart';
import '../data/level_data.dart';
import '../game/components/character/character_expression.dart';
import '../models/level.dart';
import '../services/audio_service.dart';
import '../services/save_service.dart';
import '../utils/game_constants.dart';
import '../widgets/cartoon_visuals.dart';
import '../widgets/character/character_portrait.dart';
import '../widgets/game_button.dart';
import 'ending_cutscene_screen.dart';
import 'gameplay_screen.dart';

/// Landscape Level Selection Screen showing all 10 curriculum levels,
/// lock states, and earned 1-3 stars. Reactively listens to [SaveService].
class LevelSelectionScreen extends StatefulWidget {
  const LevelSelectionScreen({super.key});

  @override
  State<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  int? _tappedLockedLevel;

  @override
  void initState() {
    super.initState();
    SaveService.instance.loadProgress();
  }

  Future<void> _openLevel(LevelModel level, bool unlocked) async {
    if (!unlocked) {
      AudioService.instance.playDialogueError();
      setState(() => _tappedLockedLevel = level.levelNumber);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'ผ่านด่านที่ ${level.levelNumber - 1} ก่อนเพื่อปลดล็อกด่าน "${level.titleTh}"',
            ),
            backgroundColor: GameColors.woodBrown,
            duration: const Duration(seconds: 2),
          ),
        );
      return;
    }

    AudioService.instance.playButtonClick();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameplayScreen(level: level),
      ),
    );
  }

  String _iconKeyForLevel(int levelNumber) {
    switch (levelNumber) {
      case 1:
        return 'banana';
      case 2:
        return 'dehydrator';
      case 3:
        return 'sun_rack';
      case 4:
        return 'pickle_jar';
      case 5:
        return 'ferment_crock';
      case 6:
        return 'cooking_pot';
      case 7:
        return 'pouch_good';
      case 8:
        return 'pantry_shelf';
      case 9:
        return 'can_good';
      default:
        return 'emblem';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GameColors.creamBackground,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: SaveService.instance,
          builder: (context, _) {
            final progress = SaveService.instance.progress;
            return Column(
              children: [
                // Compact Top Header
                Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: const BoxDecoration(
                    color: GameColors.woodBrown,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        offset: Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          AudioService.instance.playButtonClick();
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                        ),
                        tooltip: 'กลับเมนูหลัก',
                      ),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'แผนที่ภารกิจครัวกู้ภัย (10 ด่าน)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (progress.hasCompletedCampaign) ...[
                        GameButton(
                          label: 'ชมฉากจบ',
                          icon: Icons.auto_awesome_rounded,
                          compact: true,
                          backgroundColor: GameColors.orangePrimary,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => EndingCutsceneScreen(
                                  totalStars: progress.totalStars,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: GameColors.yellowPrimary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: GameColors.textDark,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${progress.totalStars}/${progress.maxPossibleStars}',
                              style: const TextStyle(
                                color: GameColors.textDark,
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Responsive Landscape Level Grid (5x2 on standard/wide, 4/2 on narrow)
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      final tip = CharacterData.levelSelectionTipFor(
                        progress.highestUnlockedLevel,
                        tappedLockedLevel: _tappedLockedLevel,
                      );
                      final showSidePanel = w >= 740;
                      final gridWidth =
                          showSidePanel ? w * 0.72 : w;
                      final crossAxisCount =
                          gridWidth >= 680 ? 5 : (gridWidth >= 460 ? 4 : 2);

                      final gridWidget = GridView.builder(
                        padding: EdgeInsets.all(showSidePanel ? 12 : 10),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: showSidePanel ? 1.0 : 1.08,
                        ),
                        itemCount: LevelData.levels.length,
                        itemBuilder: (context, index) {
                          final level = LevelData.levels[index];
                          final unlocked =
                              progress.isLevelUnlocked(level.levelNumber);
                          final stars =
                              progress.starsForLevel(level.levelNumber);
                          return _LevelTile(
                            level: level,
                            unlocked: unlocked,
                            stars: stars,
                            visualKey: _iconKeyForLevel(level.levelNumber),
                            onTap: () => _openLevel(level, unlocked),
                          );
                        },
                      );

                      if (showSidePanel) {
                        return Row(
                          children: [
                            Expanded(flex: 73, child: gridWidget),
                            Container(
                              width: (w * 0.27).clamp(198.0, 236.0),
                              margin: const EdgeInsets.fromLTRB(0, 12, 12, 12),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: GameColors.creamCard,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: tip.expression ==
                                          CharacterExpression.pout
                                      ? GameColors.orangePrimary
                                      : GameColors.cleanTeal,
                                  width: 2,
                                ),
                              ),
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      CharacterData.characterNameTh,
                                      style: TextStyle(
                                        color: GameColors.cleanTeal,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    MintPortrait(
                                      expression: tip.expression,
                                      size: 98,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      tip.textTh,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: GameColors.textDark,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      }

                      // Compact Landscape (< 740px, e.g., 640x360): slim MINT header strip + full grid
                      return Column(
                        children: [
                          Container(
                            margin: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: GameColors.tealSoft,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: GameColors.cleanTeal),
                            ),
                            child: Row(
                              children: [
                                MintPortrait(
                                  expression: tip.expression,
                                  size: 36,
                                  showFrame: false,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'มิ้น: ${tip.textTh}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: GameColors.textDark,
                                      fontSize: 11.2,
                                      fontWeight: FontWeight.w600,
                                      height: 1.25,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(child: gridWidget),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.level,
    required this.unlocked,
    required this.stars,
    required this.visualKey,
    required this.onTap,
  });

  final LevelModel level;
  final bool unlocked;
  final int stars;
  final String visualKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor =
        unlocked ? GameColors.greenPrimary : GameColors.lockGrey;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: unlocked ? GameColors.creamCard : const Color(0xFFEEEEEE),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 2.2),
            boxShadow: unlocked
                ? [
                    BoxShadow(
                      color: borderColor.withValues(alpha: 0.16),
                      offset: const Offset(0, 3),
                      blurRadius: 0,
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: unlocked
                              ? GameColors.orangePrimary
                              : GameColors.lockGrey,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'ด่าน ${level.levelNumber}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    unlocked ? Icons.play_circle_fill : Icons.lock_rounded,
                    color: unlocked
                        ? GameColors.greenPrimary
                        : GameColors.lockGrey,
                    size: 18,
                  ),
                ],
              ),
              Expanded(
                child: Center(
                  child: Opacity(
                    opacity: unlocked ? 1.0 : 0.45,
                    child: CartoonFoodIcon(visualKey: visualKey, size: 42),
                  ),
                ),
              ),
              Text(
                level.titleTh,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: unlocked ? GameColors.textDark : GameColors.lockGrey,
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  final earned = i < stars;
                  return Icon(
                    earned ? Icons.star_rounded : Icons.star_border_rounded,
                    color: earned
                        ? GameColors.yellowPrimary
                        : GameColors.woodWarm,
                    size: 17,
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
