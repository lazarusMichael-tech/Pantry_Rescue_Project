import 'dart:math' as math;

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

/// Landscape Mission Map Screen displaying all 10 rescue missions connected along
/// a warm parchment supply route, with earned stars & interactive MINT tips.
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
    AudioService.instance.playBgm(BgmTrack.gameplay);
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
    if (mounted) {
      AudioService.instance.playBgm(BgmTrack.gameplay);
    }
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
      backgroundColor: const Color(0xFFF6EBD5),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: SaveService.instance,
          builder: (context, _) {
            final progress = SaveService.instance.progress;
            return Column(
              children: [
                // Carved wooden top header
                Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF6D4C41), Color(0xFF4E342E)],
                    ),
                    border: Border(
                      bottom: BorderSide(
                        color: Color(0xFFD7A86E),
                        width: 2.0,
                      ),
                    ),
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
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.explore_rounded,
                        color: GameColors.yellowLight,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'แผนที่ภารกิจครัวกู้ภัย (10 ด่าน)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w900,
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
                          border: Border.all(
                            color: GameColors.woodBrown,
                            width: 1.5,
                          ),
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
                // Parchment Rescue Route Map + Responsive Level Grid
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const IgnorePointer(
                        child: CustomPaint(
                          painter: _MissionMapBackdropPainter(),
                        ),
                      ),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final w = constraints.maxWidth;
                          final tip = CharacterData.levelSelectionTipFor(
                            progress.highestUnlockedLevel,
                            tappedLockedLevel: _tappedLockedLevel,
                          );
                          final showSidePanel = w >= 740;
                          final gridWidth = showSidePanel ? w * 0.72 : w;
                          final crossAxisCount = gridWidth >= 680
                              ? 5
                              : (gridWidth >= 460 ? 4 : 2);

                          final gridWidget = GridView.builder(
                            padding: EdgeInsets.all(showSidePanel ? 12 : 10),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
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
                                  width: (w * 0.27).clamp(200.0, 238.0),
                                  margin:
                                      const EdgeInsets.fromLTRB(0, 12, 12, 12),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: GameColors.creamCard
                                        .withValues(alpha: 0.96),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: tip.expression ==
                                              CharacterExpression.pout
                                          ? GameColors.orangePrimary
                                          : GameColors.cleanTeal,
                                      width: 2.2,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black26,
                                        offset: Offset(0, 3),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                  child: SingleChildScrollView(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text(
                                          CharacterData.characterNameTh,
                                          style: TextStyle(
                                            color: GameColors.cleanTeal,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        MintPortrait(
                                          expression: tip.expression,
                                          size: 112,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          tip.textTh,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: GameColors.textDark,
                                            fontSize: 11.8,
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

                          // Compact Landscape (< 740px, e.g., 640x360)
                          return Column(
                            children: [
                              Container(
                                margin: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: GameColors.creamCard
                                      .withValues(alpha: 0.95),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: tip.expression ==
                                            CharacterExpression.pout
                                        ? GameColors.orangePrimary
                                        : GameColors.cleanTeal,
                                    width: 1.6,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    MintPortrait(
                                      expression: tip.expression,
                                      size: 40,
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
                    ],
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

class _MissionMapBackdropPainter extends CustomPainter {
  const _MissionMapBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Offset.zero & size;
    canvas.drawRect(
      bg,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFAF0DA), Color(0xFFF1E2C2)],
        ).createShader(bg),
    );

    // Subtle map grid lines
    final gridPaint = Paint()
      ..color = const Color(0xFF8D6E63).withValues(alpha: 0.12)
      ..strokeWidth = 1.0;
    for (double x = 0; x < size.width; x += 48) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 48) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Dashed supply trail weaving across rows
    final path = Path()
      ..moveTo(size.width * 0.08, size.height * 0.25)
      ..cubicTo(
        size.width * 0.35,
        size.height * 0.12,
        size.width * 0.55,
        size.height * 0.38,
        size.width * 0.85,
        size.height * 0.26,
      )
      ..quadraticBezierTo(
        size.width * 0.94,
        size.height * 0.50,
        size.width * 0.72,
        size.height * 0.72,
      )
      ..cubicTo(
        size.width * 0.45,
        size.height * 0.86,
        size.width * 0.25,
        size.height * 0.62,
        size.width * 0.09,
        size.height * 0.76,
      );

    final routePaint = Paint()
      ..color = const Color(0xFFA1887F).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        final seg = metric.extractPath(d, math.min(d + 12, metric.length));
        canvas.drawPath(seg, routePaint);
        d += 22;
      }
    }

    // Subtle compass rose emblem in bottom-right
    final cc = Offset(size.width - 42, size.height - 42);
    canvas.drawCircle(
      cc,
      26,
      Paint()
        ..color = const Color(0xFF8D6E63).withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
        unlocked ? GameColors.woodBrown : GameColors.lockGrey;
    final darker = Color.lerp(
          unlocked ? GameColors.greenPrimary : GameColors.lockGrey,
          Colors.black,
          0.2,
        ) ??
        borderColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: unlocked
                  ? const [Color(0xFFFFFDF8), Color(0xFFFFF5DF)]
                  : const [Color(0xFFEEEEEE), Color(0xFFE0E0E0)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: unlocked ? GameColors.greenPrimary : GameColors.lockGrey,
              width: 2.2,
            ),
            boxShadow: unlocked
                ? [
                    BoxShadow(
                      color: darker.withValues(alpha: 0.28),
                      offset: const Offset(0, 3.5),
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
                    child: CartoonFoodIcon(visualKey: visualKey, size: 44),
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
