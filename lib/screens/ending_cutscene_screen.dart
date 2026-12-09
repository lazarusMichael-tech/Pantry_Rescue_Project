import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/character_data.dart';
import '../data/ending_narrative_data.dart';
import '../game/components/character/character_expression.dart';
import '../models/ending.dart';
import '../models/level.dart';
import '../services/audio_service.dart';
import '../utils/game_constants.dart';
import '../widgets/character/character_portrait.dart';
import '../widgets/ending_scene_backdrop.dart';
import '../widgets/game_button.dart';
import 'level_selection_screen.dart';
import 'result_screen.dart';

/// Star-based Multiple Endings cutscene shown when completing Level 10,
/// culminating in an emotional multi-beat epilogue with partner MINT.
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
  late List<CharacterDialogueLine> _mintBeats;
  int _slideIndex = 0;
  int _visibleChars = 0;
  int _epilogueBeatIndex = 0;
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
      _epilogueBeatIndex = 0;
      _loadEnding();
    }
  }

  void _loadEnding() {
    _ending = EndingNarrativeData.endingForStars(widget.totalStars);
    _mintBeats = CharacterData.endingEpilogueBeats(_ending.tier);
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

  void _advanceMintEpilogueBeat() {
    AudioService.instance.playDialogueClick();
    setState(() {
      _epilogueBeatIndex = (_epilogueBeatIndex + 1) % _mintBeats.length;
    });
  }

  @override
  void dispose() {
    _typewriterTimer?.cancel();
    _typewriterTimer = null;
    AudioService.instance.stopFoley();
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

  Widget _buildMintEpilogueCard({
    required Color accent,
    required bool isGolden,
    required CharacterDialogueLine activeMintBeat,
    required bool compact,
  }) {
    final portrait = MintPortrait(
      expression: activeMintBeat.expression,
      size: compact ? 58 : 88,
      goldenGlow: isGolden && _epilogueBeatIndex > 0,
    );
    final beatButton = Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accent),
      ),
      child: Text(
        _epilogueBeatIndex == 0 ? 'ฟังคำพูดจากใจมิ้นต่อ ›' : '‹ ฟังอีกรอบ',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9.8,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    final headerText = Text(
      'บทส่งท้ายจากหัวใจของมิ้น (${_epilogueBeatIndex + 1}/${_mintBeats.length})',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: isGolden ? GameColors.yellowLight : const Color(0xFF80CBC4),
        fontSize: compact ? 10.2 : 11,
        fontWeight: FontWeight.w900,
      ),
    );

    return GestureDetector(
      onTap: _advanceMintEpilogueBeat,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(compact ? 8 : 11),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              accent.withValues(alpha: 0.24),
              const Color(0xFF281D16).withValues(alpha: 0.92),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent, width: 1.6),
        ),
        child: compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      portrait,
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            headerText,
                            const SizedBox(height: 4),
                            beatButton,
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'มิ้น: ${activeMintBeat.textTh}',
                            style: const TextStyle(
                              color: Color(0xFFFFE082),
                              fontSize: 11.4,
                              fontWeight: FontWeight.bold,
                              height: 1.32,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _ending.encouragementTh,
                            style: const TextStyle(
                              color: Color(0xFFFFF3E0),
                              fontSize: 10.6,
                              height: 1.28,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  portrait,
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: headerText),
                            const SizedBox(width: 6),
                            beatButton,
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'มิ้น: ${activeMintBeat.textTh}',
                          style: const TextStyle(
                            color: Color(0xFFFFE082),
                            fontSize: 12.2,
                            fontWeight: FontWeight.bold,
                            height: 1.36,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _ending.encouragementTh,
                          style: const TextStyle(
                            color: Color(0xFFFFF3E0),
                            fontSize: 11.4,
                            height: 1.32,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentColorForTier(_ending.tier);
    final isLastSlide = _slideIndex == _ending.slidesTh.length - 1;
    final shownText = _currentSlideText.substring(
      0,
      _visibleChars.clamp(0, _currentSlideText.length),
    );
    final activeMintBeat = _mintBeats[_epilogueBeatIndex % _mintBeats.length];
    final isGolden = _ending.tier == EndingTier.trueGolden;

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
                      horizontal: compact ? 12 : 22,
                      vertical: compact ? 8 : 14,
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
                                    color: isGolden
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
                        const SizedBox(height: 6),
                        Text(
                          _ending.titleTh,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: compact ? 17 : 21,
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
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Narrative Slide Card + Deep MINT Epilogue beat card
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(compact ? 10 : 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1A1612)
                                  .withValues(alpha: 0.84),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: accent, width: 2),
                            ),
                            child: isLastSlide && compact
                                ? Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(
                                        flex: 5,
                                        child: SingleChildScrollView(
                                          child: AnimatedSwitcher(
                                            duration: const Duration(
                                                milliseconds: 240),
                                            child: Text(
                                              shownText.isEmpty
                                                  ? ' '
                                                  : shownText,
                                              key: ValueKey<int>(_slideIndex),
                                              style: const TextStyle(
                                                color: Color(0xFFFFF8E7),
                                                fontSize: 12.2,
                                                height: 1.42,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        flex: 6,
                                        child: _buildMintEpilogueCard(
                                          accent: accent,
                                          isGolden: isGolden,
                                          activeMintBeat: activeMintBeat,
                                          compact: true,
                                        ),
                                      ),
                                    ],
                                  )
                                : SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        AnimatedSwitcher(
                                          duration:
                                              const Duration(milliseconds: 240),
                                          child: Text(
                                            shownText.isEmpty ? ' ' : shownText,
                                            key: ValueKey<int>(_slideIndex),
                                            style: const TextStyle(
                                              color: Color(0xFFFFF8E7),
                                              fontSize: 13.5,
                                              height: 1.48,
                                            ),
                                          ),
                                        ),
                                        if (isLastSlide) ...[
                                          const SizedBox(height: 10),
                                          _buildMintEpilogueCard(
                                            accent: accent,
                                            isGolden: isGolden,
                                            activeMintBeat: activeMintBeat,
                                            compact: false,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Slide Indicators + Navigation Actions
                        Row(
                          children: [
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
                                foregroundColor: isGolden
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
