import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../game/components/character/character_controller.dart';
import '../game/pantry_rescue_game.dart';
import '../game/systems/gameplay_controller.dart';
import '../models/level.dart';
import '../services/audio_service.dart';
import '../services/save_service.dart';
import '../utils/game_constants.dart';
import '../widgets/character/character_panel.dart';
import '../widgets/gameplay/gameplay_hud_bar.dart';
import '../widgets/gameplay/gameplay_phase_panels.dart';
import '../widgets/gameplay/pause_overlay.dart';
import '../widgets/tutorial_overlay.dart';
import 'ending_cutscene_screen.dart';
import 'game_over_screen.dart';
import 'result_screen.dart';

/// Thin coordinator screen connecting Flame's [PantryRescueGame] canvas,
/// [GameplayController], app lifecycle pause observer, and modular Flutter UI.
class GameplayScreen extends StatefulWidget {
  const GameplayScreen({
    super.key,
    required this.level,
  });

  final LevelModel level;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen>
    with WidgetsBindingObserver {
  late final GameplayController _controller;
  late final CharacterController _characterController;
  late final PantryRescueGame _flameGame;
  bool _navigatedToResult = false;
  bool _showTutorial = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = GameplayController(level: widget.level);
    _characterController = CharacterController();
    _flameGame = PantryRescueGame(controller: _controller);
    _controller.addListener(_onGameStateChanged);

    if (widget.level.levelNumber == 1 &&
        !SaveService.instance.progress.tutorialCompleted) {
      _showTutorial = true;
      _controller.pause();
    }
    _characterController.attachToGameplay(
      _controller,
      startExpandedOnFirstPlay: !_showTutorial,
    );
    AudioService.instance.playBgm(
      widget.level.timeLimitSeconds != null
          ? BgmTrack.crisis
          : BgmTrack.gameplay,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _controller.pause();
      _characterController.setPaused(true);
      AudioService.instance.pauseBgm();
    } else if (state == AppLifecycleState.resumed) {
      AudioService.instance.resumeBgm();
    }
  }

  void _onGameStateChanged() {
    if (!mounted) return;
    if ((_controller.phase == GameplayPhase.completed ||
            _controller.phase == GameplayPhase.failed) &&
        !_navigatedToResult) {
      _navigatedToResult = true;
      _finishAndGoToResult();
    }
  }

  Future<void> _finishAndGoToResult() async {
    final result = _controller.buildResult();
    if (!result.passed) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => GameOverScreen(result: result),
        ),
      );
      return;
    }

    final savedProgress = await SaveService.instance.saveLevelResult(result);
    if (!mounted) return;

    if (result.levelNumber == GameConstants.totalLevels) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => EndingCutsceneScreen(
            totalStars: savedProgress.totalStars,
            level10Result: result,
          ),
        ),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ResultScreen(result: result),
        ),
      );
    }
  }

  void _togglePause() {
    AudioService.instance.playButtonClick();
    if (_controller.isPaused) {
      _controller.resume();
      _characterController.setPaused(_showTutorial);
    } else {
      _controller.pause();
      _characterController.setPaused(true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AudioService.instance.stopFoley();
    _controller.removeListener(_onGameStateChanged);
    _characterController.dispose();
    _flameGame.cleanup();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (!_controller.isPaused) {
          _controller.pause();
          _characterController.setPaused(true);
        } else {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: GameColors.creamBackground,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  ListenableBuilder(
                    listenable: _controller,
                    builder: (context, _) => GameplayHudBar(
                      controller: _controller,
                      characterController: _characterController,
                      onHelpPressed: () {
                        _controller.pause();
                        _characterController.setPaused(true);
                        setState(() => _showTutorial = true);
                      },
                      onPausePressed: _togglePause,
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final wideScreen = constraints.maxWidth >= 740;
                        final sideW = (constraints.maxWidth * 0.27)
                            .clamp(200.0, 238.0);
                        return Stack(
                          children: [
                            // Permanent Row structure so GameWidget is NEVER reparented/unmounted
                            // when MINT's side panel opens or collapses.
                            Row(
                              children: [
                                Expanded(
                                  child: Stack(
                                    children: [
                                      Positioned.fill(
                                        child: GameWidget<PantryRescueGame>(
                                          game: _flameGame,
                                        ),
                                      ),
                                      Positioned(
                                        top: 6,
                                        left: 10,
                                        right: 10,
                                        child: ListenableBuilder(
                                          listenable: Listenable.merge([
                                            _controller,
                                            _characterController,
                                          ]),
                                          builder: (context, _) =>
                                              _buildTopNoticeRow(wideScreen),
                                        ),
                                      ),
                                      Align(
                                        alignment: Alignment.bottomCenter,
                                        child: ListenableBuilder(
                                          listenable: _controller,
                                          builder: (context, _) =>
                                              GameplayPhasePanel(
                                            controller: _controller,
                                            maxAvailableHeight:
                                                constraints.maxHeight,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ListenableBuilder(
                                  listenable: _characterController,
                                  builder: (context, _) {
                                    if (!_characterController.isPanelExpanded ||
                                        !wideScreen) {
                                      return const SizedBox.shrink();
                                    }
                                    return SizedBox(
                                      width: sideW,
                                      child: CharacterSidePanel(
                                        controller: _characterController,
                                        compact: true,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            // Non-blocking top-right side drawer on compact phones (< 740px)
                            ListenableBuilder(
                              listenable: _characterController,
                              builder: (context, _) {
                                if (!_characterController.isPanelExpanded ||
                                    wideScreen) {
                                  return const SizedBox.shrink();
                                }
                                return Positioned(
                                  top: 4,
                                  right: 6,
                                  width: 224,
                                  bottom: 4,
                                  child: Align(
                                    alignment: Alignment.topRight,
                                    child: CharacterSidePanel(
                                      controller: _characterController,
                                      compact: true,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
              ListenableBuilder(
                listenable: _controller,
                builder: (context, _) {
                  if (!_controller.isPaused || _showTutorial) {
                    return const SizedBox.shrink();
                  }
                  return PauseOverlay(
                    level: widget.level,
                    onResume: () {
                      _controller.resume();
                      _characterController.setPaused(false);
                    },
                    onRestart: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => GameplayScreen(level: widget.level),
                        ),
                      );
                    },
                    onExit: () => Navigator.of(context).pop(),
                  );
                },
              ),
              if (_showTutorial)
                TutorialOverlay(
                  onClose: () {
                    SaveService.instance.setTutorialCompleted(true);
                    setState(() => _showTutorial = false);
                    _controller.resume();
                    _characterController.setPaused(false);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopNoticeRow(bool wideScreen) {
    final feedback = _buildFeedbackBanner();
    final line = _characterController.currentLine;
    final showCompactMint = line != null &&
        !_characterController.isHidden &&
        (!_characterController.isPanelExpanded || !wideScreen);

    if (!showCompactMint) {
      return IgnorePointer(child: Center(child: feedback));
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          flex: 5,
          child: CharacterCompactBanner(
            line: line,
            expression: _characterController.expression,
            onTapExpand: () => _characterController.expandPanel(
              levelNumber: _controller.level.levelNumber,
              phase: _controller.phase,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          flex: 6,
          child: IgnorePointer(
            child: Align(
              alignment: Alignment.topRight,
              child: feedback,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackBanner() {
    final banner = _controller.feedbackBanner;
    if (banner == null) return const SizedBox.shrink();

    Color bg;
    switch (banner.type) {
      case FeedbackType.success:
        bg = GameColors.greenPrimary;
        break;
      case FeedbackType.danger:
        bg = GameColors.dangerRed;
        break;
      case FeedbackType.warning:
        bg = GameColors.orangePrimary;
        break;
      case FeedbackType.info:
        bg = GameColors.woodBrown;
        break;
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: Container(
        key: ValueKey<String>('${banner.timestamp.microsecondsSinceEpoch}'),
        constraints: const BoxConstraints(maxWidth: 680),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: bg.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          banner.message,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
