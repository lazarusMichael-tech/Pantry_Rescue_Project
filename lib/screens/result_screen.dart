import 'package:material_ui/material_ui.dart';

import '../data/character_data.dart';
import '../data/level_data.dart';
import '../models/level.dart';
import '../utils/game_constants.dart';
import '../widgets/character/character_portrait.dart';
import '../widgets/game_button.dart';
import '../widgets/shimmer_card.dart';
import 'gameplay_screen.dart';
import 'level_selection_screen.dart';

/// End-of-level Result Screen displaying stars (1-3), score, accuracy,
/// spoiled items caught, curriculum knowledge summary, and navigation actions.
class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.result,
  });

  final LevelResult result;

  @override
  Widget build(BuildContext context) {
    final hasNextLevel =
        result.passed && result.levelNumber < GameConstants.totalLevels;
    final mintLine = CharacterData.resultLine(result);

    return Scaffold(
      backgroundColor: GameColors.creamBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Left Score & Stars Panel
              Expanded(
                flex: 5,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: GameColors.creamCard,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: result.passed
                          ? GameColors.greenPrimary
                          : GameColors.dangerRed,
                      width: 3,
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          result.passed
                              ? Icons.emoji_events_rounded
                              : Icons.heart_broken_rounded,
                          color: result.passed
                              ? GameColors.yellowPrimary
                              : GameColors.dangerRed,
                          size: 46,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          result.passed
                              ? 'ภารกิจสำเร็จ!'
                              : 'ภารกิจยังไม่ผ่าน',
                          style: TextStyle(
                            color: result.passed
                                ? GameColors.greenPrimary
                                : GameColors.dangerRed,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          'ด่านที่ ${result.levelNumber}: ${result.levelTitleTh}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: GameColors.textDark,
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(3, (i) {
                            final earned = i < result.stars;
                            return TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: 0.4, end: 1.0),
                              duration: Duration(milliseconds: 350 + i * 160),
                              curve: Curves.elasticOut,
                              builder: (context, scale, child) {
                                return Transform.scale(
                                  scale: earned ? scale : 1.0,
                                  child: child,
                                );
                              },
                              child: Icon(
                                earned
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                color: earned
                                    ? GameColors.yellowPrimary
                                    : GameColors.woodWarm,
                                size: 40,
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 12),
                        _MetricRow(
                          label: 'คะแนนรวม',
                          value: '${result.score}',
                        ),
                        _MetricRow(
                          label: 'ความแม่นยำ',
                          value: '${result.accuracyPercent}%',
                        ),
                        _MetricRow(
                          label: 'คัดของเสียอันตรายทิ้ง',
                          value: '${result.spoiledCaughtCount} รายการ',
                        ),
                        if (!result.passed && result.failureReasonTh != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: GameColors.dangerSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              result.failureReasonTh!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: GameColors.dangerRed,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Right Knowledge Takeaway & Actions Panel
              Expanded(
                flex: 5,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: ShimmerCard(
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: GameColors.greenSoft,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: GameColors.greenLight,
                              width: 2,
                            ),
                          ),
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: GameColors.creamCard,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: GameColors.cleanTeal),
                                ),
                                child: Row(
                                  children: [
                                    MintPortrait(
                                      expression: mintLine.expression,
                                      size: 48,
                                      showFrame: false,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'มิ้น: ${mintLine.textTh}',
                                        style: const TextStyle(
                                          color: GameColors.textDark,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          height: 1.3,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Row(
                                children: [
                                  Icon(
                                    Icons.lightbulb_rounded,
                                    color: GameColors.orangePrimary,
                                  ),
                                  SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'สรุปเกร็ดความรู้ท้ายด่าน',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: GameColors.greenPrimary,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                result.takeawayTh,
                                style: const TextStyle(
                                  color: GameColors.textDark,
                                  fontSize: 13.5,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                    if (hasNextLevel) ...[
                      GameButton(
                        label: 'ไปด่านถัดไป (ด่าน ${result.levelNumber + 1})',
                        icon: Icons.arrow_forward_rounded,
                        backgroundColor: GameColors.greenPrimary,
                        expand: true,
                        onPressed: () {
                          final next =
                              LevelData.byNumber(result.levelNumber + 1);
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute<void>(
                              builder: (_) => GameplayScreen(level: next),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: GameButton(
                            label: 'เล่นซ้ำ',
                            icon: Icons.refresh_rounded,
                            backgroundColor: GameColors.orangePrimary,
                            compact: true,
                            expand: true,
                            onPressed: () {
                              final current =
                                  LevelData.byNumber(result.levelNumber);
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      GameplayScreen(level: current),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GameButton(
                            label: 'เลือกด่าน',
                            icon: Icons.map_rounded,
                            backgroundColor: GameColors.cleanTeal,
                            compact: true,
                            expand: true,
                            onPressed: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute<void>(
                                  builder: (_) => const LevelSelectionScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GameButton(
                      label: 'กลับเมนูหลัก',
                      icon: Icons.home_rounded,
                      backgroundColor: GameColors.woodLight,
                      compact: true,
                      expand: true,
                      onPressed: () {
                        Navigator.of(context)
                            .popUntil((route) => route.isFirst);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: GameColors.textMuted, fontSize: 13),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: GameColors.textDark,
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
