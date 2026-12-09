import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/character_data.dart';
import '../data/ending_narrative_data.dart';
import '../data/level_data.dart';
import '../game/components/character/character_expression.dart';
import '../models/ending.dart';
import '../models/level.dart';
import '../services/audio_service.dart';
import '../utils/game_constants.dart';
import '../widgets/character/character_portrait.dart';
import '../widgets/ending_scene_backdrop.dart';
import '../widgets/game_button.dart';
import 'gameplay_screen.dart';

/// Fallout 2-inspired context-specific Game Over screen paired with MINT's
/// deeply emotional companion vows alongside the gritty sepia vignette.
class GameOverScreen extends StatefulWidget {
  const GameOverScreen({
    super.key,
    required this.result,
  });

  final LevelResult result;

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> {
  late GameOverNarrative _narrative;
  late String _fullNarration;
  Timer? _typewriterTimer;
  int _visibleChars = 0;
  int _mintBeatIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadNarrative();
    AudioService.instance.playGameOverTone();
  }

  @override
  void didUpdateWidget(covariant GameOverScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.result.gameOverReason != widget.result.gameOverReason ||
        oldWidget.result.levelNumber != widget.result.levelNumber) {
      _visibleChars = 0;
      _mintBeatIndex = 0;
      _loadNarrative();
    }
  }

  void _loadNarrative() {
    final reason =
        widget.result.gameOverReason ?? GameOverReason.preservationFailed;
    _narrative = EndingNarrativeData.gameOverFor(reason);
    _fullNarration = _narrative.narrationParagraphsTh.join('\n\n');
    _startTypewriter();
  }

  void _startTypewriter() {
    _typewriterTimer?.cancel();
    _typewriterTimer = Timer.periodic(const Duration(milliseconds: 22), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_visibleChars >= _fullNarration.length) {
        t.cancel();
        return;
      }
      setState(() {
        _visibleChars = (_visibleChars + 3).clamp(0, _fullNarration.length);
      });
    });
  }

  void _revealAllImmediately() {
    if (_visibleChars >= _fullNarration.length) return;
    _typewriterTimer?.cancel();
    setState(() {
      _visibleChars = _fullNarration.length;
    });
  }

  void _nextMintBeat(int totalBeats) {
    AudioService.instance.playDialogueClick();
    setState(() {
      _mintBeatIndex = (_mintBeatIndex + 1) % totalBeats;
    });
  }

  @override
  void dispose() {
    _typewriterTimer?.cancel();
    _typewriterTimer = null;
    AudioService.instance.stopFoley();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTypingDone = _visibleChars >= _fullNarration.length;
    final shownText = _fullNarration.substring(0, _visibleChars);
    final reason =
        widget.result.gameOverReason ?? GameOverReason.preservationFailed;
    final mintBeats = CharacterData.gameOverHeartfeltLines(reason);
    final activeBeat = mintBeats[_mintBeatIndex % mintBeats.length];

    return Scaffold(
      backgroundColor: const Color(0xFF1A140F),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _revealAllImmediately,
        child: Stack(
          fit: StackFit.expand,
          children: [
            EndingSceneBackdrop(
              sceneKey: _narrative.sceneKey,
              assetPath: _narrative.assetPath,
              isGameOver: true,
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 700;
                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 12 : 22,
                      vertical: compact ? 8 : 14,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top Fallout-style dossier banner
                        Row(
                          children: [
                            Flexible(
                              flex: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3E2723)
                                      .withValues(alpha: 0.9),
                                  border: Border.all(
                                    color: const Color(0xFFD7A86E),
                                    width: 1.4,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  _narrative.codeTag,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFFFFD54F),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              flex: 4,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.65),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: Colors.white24),
                                  ),
                                  child: Text(
                                    'ด่านที่ ${widget.result.levelNumber}: ${widget.result.levelTitleTh}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFFE0D2B8),
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        // Headline
                        Text(
                          _narrative.headlineTh,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFFFFD180),
                            fontSize: compact ? 18 : 22,
                            fontWeight: FontWeight.w900,
                            shadows: const [
                              Shadow(
                                color: Colors.black,
                                offset: Offset(0, 2),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          _narrative.subtitleEn,
                          style: const TextStyle(
                            color: Color(0xFFB8A286),
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Split Sepia Dossier (Left) + MINT's Emotional Companion Panel (Right)
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                flex: 6,
                                child: Container(
                                  padding: EdgeInsets.all(compact ? 10 : 13),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF17110C)
                                        .withValues(alpha: 0.86),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: const Color(0xFF8D6E63),
                                      width: 1.8,
                                    ),
                                  ),
                                  child: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          shownText.isEmpty ? ' ' : shownText,
                                          style: const TextStyle(
                                            color: Color(0xFFF3E5CF),
                                            fontSize: 13,
                                            height: 1.46,
                                          ),
                                        ),
                                        if (!isTypingDone) ...[
                                          const SizedBox(height: 4),
                                          const Text(
                                            'แตะหน้าจอเพื่อแสดงข้อความทั้งหมด...',
                                            style: TextStyle(
                                              color: Color(0xFFA1887F),
                                              fontSize: 10,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 8),
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.all(9),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF3A1D19)
                                                .withValues(alpha: 0.88),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                              color: const Color(0xFFE57373)
                                                  .withValues(alpha: 0.6),
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              if (widget.result
                                                      .failureReasonTh !=
                                                  null) ...[
                                                Text(
                                                  'สาเหตุล่าสุด: ${widget.result.failureReasonTh}',
                                                  style: const TextStyle(
                                                    color: Color(0xFFFFCDD2),
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                              ],
                                              Text(
                                                _narrative.lessonNoteTh,
                                                style: const TextStyle(
                                                  color: Color(0xFFFFE0B2),
                                                  fontSize: 11.5,
                                                  height: 1.32,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              // Right: MINT's Emotional Reaction & Promise (portrait & beat pill pinned above scroll)
                              Expanded(
                                flex: 4,
                                child: GestureDetector(
                                  onTap: () => _nextMintBeat(mintBeats.length),
                                  child: Container(
                                    padding: EdgeInsets.all(compact ? 8 : 11),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF241712)
                                          .withValues(alpha: 0.90),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: activeBeat.expression ==
                                                CharacterExpression.pout
                                            ? GameColors.orangeLight
                                            : const Color(0xFFE57373),
                                        width: 1.8,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        if (compact)
                                          Row(
                                            children: [
                                              MintPortrait(
                                                expression:
                                                    activeBeat.expression,
                                                size: 56,
                                                isDangerTint:
                                                    activeBeat.expression ==
                                                        CharacterExpression
                                                            .worried,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    const Text(
                                                      CharacterData
                                                          .characterNameTh,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        color:
                                                            Color(0xFFFFD54F),
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 3),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 6,
                                                        vertical: 2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                            0xFF3E2723),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                        border: Border.all(
                                                          color: const Color(
                                                              0xFFD7A86E),
                                                        ),
                                                      ),
                                                      child: Text(
                                                        _mintBeatIndex == 0
                                                            ? 'ฟังความในใจมิ้นต่อ (1/2) ›'
                                                            : '‹ อ่านความรู้สึกแรก (2/2)',
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          color:
                                                              Color(0xFFFFE082),
                                                          fontSize: 9.2,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          )
                                        else ...[
                                          MintPortrait(
                                            expression: activeBeat.expression,
                                            size: 84,
                                            isDangerTint:
                                                activeBeat.expression ==
                                                    CharacterExpression.worried,
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            _mintBeatIndex == 0
                                                ? 'ฟังความในใจมิ้นต่อ (1/2) ›'
                                                : '‹ อ่านความรู้สึกแรก (2/2)',
                                            style: const TextStyle(
                                              color: Color(0xFFD7A86E),
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 6),
                                        Expanded(
                                          child: Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF140D0A)
                                                  .withValues(alpha: 0.78),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: Colors.white12,
                                              ),
                                            ),
                                            child: SingleChildScrollView(
                                              child: Text(
                                                'มิ้น: ${activeBeat.textTh}',
                                                style: const TextStyle(
                                                  color: Color(0xFFFFE8C8),
                                                  fontSize: 11.4,
                                                  fontWeight: FontWeight.w600,
                                                  height: 1.34,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              flex: 6,
                              child: GameButton(
                                label:
                                    'ย้อนกลับไปแก้ไขภารกิจ (เล่นด่านนี้อีกครั้ง)',
                                icon: Icons.replay_rounded,
                                compact: compact,
                                expand: true,
                                isPrimaryHero: true,
                                backgroundColor: GameColors.orangePrimary,
                                onPressed: () {
                                  final retryLevel = LevelData.byNumber(
                                    widget.result.levelNumber,
                                  );
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          GameplayScreen(level: retryLevel),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 4,
                              child: GameButton(
                                label: 'กลับสู่เมนูหลัก',
                                icon: Icons.home_rounded,
                                compact: compact,
                                expand: true,
                                backgroundColor: const Color(0xFF5D4037),
                                onPressed: () {
                                  Navigator.of(context)
                                      .popUntil((route) => route.isFirst);
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
