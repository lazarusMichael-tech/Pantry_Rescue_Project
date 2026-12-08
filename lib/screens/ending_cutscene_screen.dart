import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/character_data.dart';
import '../data/ending_narrative_data.dart';
import '../models/ending.dart';
import '../models/level.dart';
import '../services/audio_service.dart';
import '../utils/game_constants.dart';
import '../widgets/character/character_portrait.dart';
import '../widgets/ending_scene_backdrop.dart';
import '../widgets/game_button.dart';
import 'level_selection_screen.dart';
import 'result_screen.dart';

/// Star-based Multiple Endings cutscene shown when completing Level 10
/// (and replayable anytime afterwards from Main Menu or Level Selection).
class EndingCutsceneScreen extends StatefulWidget {
  const EndingCutsceneScreen({
    super.key,
    required this.totalStars,
    this.level10Result,
  });

  final int totalStars;
  final LevelResult? level10Result;

  @override
  State<EndingCutsceneScreen> createState() => _EndingCutsceneScreenState();
}

class _EndingCutsceneScreenState extends State<EndingCutsceneScreen> {
  late EndingNarrative _ending;
  int _slideIndex = 0;
  int _visibleChars = 0;
  Timer? _typewriterTimer;

  @override
  void initState() {
    super.initState();
    _loadEnding();
    AudioService.instance.playEndingFanfare(_ending.tier);
  }

  @override
  void didUpdateWidget(covariant EndingCutsceneScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.totalStars != widget.totalStars) {
      _slideIndex = 0;
      _loadEnding();
    }
  }

  void _loadEnding() {
    _ending = EndingNarrativeData.endingForStars(widget.totalStars);
    _startTypewriterForSlide();
  }

  String get _currentSlideText => _ending.slidesTh[_slideIndex];

  void _startTypewriterForSlide() {
    _typewriterTimer?.cancel();
    _visibleChars = 0;
    _typewriterTimer = Timer.periodic(const Duration(milliseconds: 18), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_visibleChars >= _currentSlideText.length) {
        t.cancel();
        return;
      }
      setState(() {
        _visibleChars = (_visibleChars + 4).clamp(0, _currentSlideText.length);
      });
    });
  }

  void _revealSlideImmediately() {
    if (_visibleChars >= _currentSlideText.length) return;
    _typewriterTimer?.cancel();
    setState(() {
      _visibleChars = _currentSlideText.length;
    });
  }

  void _nextSlide() {
    if (_slideIndex < _ending.slidesTh.length - 1) {
      setState(() {
        _slideIndex++;
      });
      _startTypewriterForSlide();
    }
  }

  void _jumpToFinalSlide() {
    _typewriterTimer?.cancel();
    setState(() {
      _slideIndex = _ending.slidesTh.length - 1;
      _visibleChars = _currentSlideText.length;
    });
  }

  @override
  void dispose() {
    _typewriterTimer?.cancel();
    _typewriterTimer = null;
    super.dispose();
  }

  Color _accentColorForTier(EndingTier tier) {
    switch (tier) {
      case EndingTier.normal:
        return GameColors.orangePrimary;
      case EndingTier.good:
        return GameColors.greenPrimary;
      case EndingTier.trueGolden:
        return GameColors.yellowPrimary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentColorForTier(_ending.tier);
    final isLastSlide = _slideIndex == _ending.slidesTh.length - 1;
    final shownText = _currentSlideText.substring(
      0,
      _visibleChars.clamp(0, _currentSlideText.length),
    );

    return Scaffold(
      backgroundColor: const Color(0xFF1E1A16),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _revealSlideImmediately,
        child: Stack(
          fit: StackFit.expand,
          children: [
            EndingSceneBackdrop(
              sceneKey: _ending.sceneKey,
              assetPath: _ending.assetPath,
              isGameOver: false,
              endingTier: _ending.tier,
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 700;
                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 14 : 24,
                      vertical: compact ? 10 : 16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top Header: Ending Badge + Total Stars Pill
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: accent, width: 1.5),
                                ),
                                child: Text(
                                  _ending.badgeTh,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: _ending.tier == EndingTier.trueGolden
                                        ? GameColors.yellowLight
                                        : Colors.white,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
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
                                    '${widget.totalStars}/${GameConstants.totalLevels * 3} ดาว',
                                    style: const TextStyle(
                                      color: GameColors.textDark,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _ending.titleTh,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: compact ? 18 : 22,
                            fontWeight: FontWeight.w900,
                            shadows: const [
                              Shadow(
                                color: Colors.black87,
                                offset: Offset(0, 2),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${_ending.subtitleEn} • ${_ending.starRangeLabelTh}',
                          style: const TextStyle(
                            color: Color(0xFFFFE082),
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Narrative Slide Card + MINT Companion epilogue note
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1A1612)
                                  .withValues(alpha: 0.80),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: accent, width: 2),
                            ),
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 240),
                                    child: Text(
                                      shownText.isEmpty ? ' ' : shownText,
                                      key: ValueKey<int>(_slideIndex),
                                      style: const TextStyle(
                                        color: Color(0xFFFFF8E7),
                                        fontSize: 14,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                  if (isLastSlide) ...[
                                    const SizedBox(height: 12),
                                    Builder(
                                      builder: (context) {
                                        final mintEnding =
                                            CharacterData.endingRemark(
                                          _ending.tier,
                                        );
                                        return Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color:
                                                accent.withValues(alpha: 0.22),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(color: accent),
                                          ),
                                          child: Row(
                                            children: [
                                              MintPortrait(
                                                expression:
                                                    mintEnding.expression,
                                                size: 52,
                                                showFrame: false,
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'มิ้น: ${mintEnding.textTh}',
                                                      style: const TextStyle(
                                                        color:
                                                            Color(0xFFFFE082),
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        height: 1.35,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      _ending.encouragementTh,
                                                      style: const TextStyle(
                                                        color:
                                                            Color(0xFFFFF3E0),
                                                        fontSize: 12,
                                                        height: 1.35,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Slide Indicators + Navigation Actions
                        Row(
                          children: [
                            // Slide dots
                            Row(
                              children: List.generate(_ending.slidesTh.length,
                                  (index) {
                                final active = index == _slideIndex;
                                return Container(
                                  width: active ? 22 : 8,
                                  height: 8,
                                  margin: const EdgeInsets.only(right: 6),
                                  decoration: BoxDecoration(
                                    color: active ? accent : Colors.white38,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                );
                              }),
                            ),
                            const Spacer(),
                            if (!isLastSlide) ...[
                              GameButton(
                                label: 'ข้ามไปสรุป',
                                compact: true,
                                backgroundColor: GameColors.woodLight,
                                onPressed: _jumpToFinalSlide,
                              ),
                              const SizedBox(width: 8),
                              GameButton(
                                label: 'สไลด์ถัดไป',
                                icon: Icons.arrow_forward_rounded,
                                compact: true,
                                backgroundColor: accent,
                                foregroundColor:
                                    _ending.tier == EndingTier.trueGolden
                                        ? GameColors.textDark
                                        : Colors.white,
                                onPressed: _nextSlide,
                              ),
                            ] else ...[
                              if (widget.level10Result != null) ...[
                                GameButton(
                                  label: 'ดูสรุปคะแนนด่าน 10',
                                  icon: Icons.assessment_rounded,
                                  compact: true,
                                  backgroundColor: GameColors.orangePrimary,
                                  onPressed: () {
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute<void>(
                                        builder: (_) => ResultScreen(
                                          result: widget.level10Result!,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(width: 8),
                              ],
                              GameButton(
                                label: 'เก็บดาวเพิ่ม',
                                icon: Icons.map_rounded,
                                compact: true,
                                backgroundColor: GameColors.cleanTeal,
                                onPressed: () {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          const LevelSelectionScreen(),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 8),
                              GameButton(
                                label: 'กลับเมนูหลัก',
                                icon: Icons.home_rounded,
                                compact: true,
                                backgroundColor: GameColors.woodBrown,
                                onPressed: () {
                                  Navigator.of(context)
                                      .popUntil((route) => route.isFirst);
                                },
                              ),
                            ],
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
